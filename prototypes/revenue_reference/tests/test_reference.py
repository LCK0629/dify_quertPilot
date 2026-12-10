"""Executable *offline prototype* tests, not PostgreSQL/security acceptance."""

from dataclasses import replace
from decimal import Decimal
import unittest

from prototypes.revenue_reference.reference import (
    Contribution,
    ReferenceMonth,
    UnsafeEvidenceError,
    diagnose_adjacent_months,
)

D = Decimal


def fixture(
    month: str, gross: str, discount: str, refund: str,
    categories: dict[str, str], stores: dict[str, str],
    **overrides: object,
) -> ReferenceMonth:
    args = dict(
        month=month,
        gross=D(gross),
        discounts=D(discount),
        signed_refunds=D(refund),
        categories={k: D(v) for k, v in categories.items()},
        stores={k: D(v) for k, v in stores.items()},
        metric_version="M04-v1.0",
        scope_fingerprint="TEST-ONLY-same-scope",
        snapshot_id="TEST-ONLY-snapshot-001",
        data_as_of="2026-11-03T10:00:00+08:00",
        reporting_state="FINAL",
    )
    args.update(overrides)
    return ReferenceMonth(**args)


def previous() -> ReferenceMonth:
    # Net M04: 110,000 - 6,000 - 4,000 = 100,000 SGD.
    return fixture(
        "2026-09", "110000.00", "6000.00", "4000.00",
        {"Electronics": "50000.00", "Clothing": "30000.00", "Home": "20000.00"},
        {"Store A": "60000.00", "Store B": "40000.00"},
    )


def current() -> ReferenceMonth:
    # Net M04: 100,000 - 6,500 - 3,500 = 90,000 SGD.
    return fixture(
        "2026-10", "100000.00", "6500.00", "3500.00",
        {"Electronics": "42000.00", "Clothing": "26000.00", "Home": "22000.00"},
        {"Store A": "53000.00", "Store B": "37000.00"},
    )


class RevenueReferenceTests(unittest.TestCase):
    def test_revenue_decline_and_exact_reconciliation(self) -> None:
        result = diagnose_adjacent_months(previous(), current())
        self.assertEqual(result.prior_net_sgd, D("100000"))
        self.assertEqual(result.current_net_sgd, D("90000"))
        self.assertEqual(result.delta_sgd, D("-10000"))
        self.assertEqual(result.change_percent, D("-10"))
        self.assertEqual(
            result.category_changes,
            (
                Contribution("Electronics", D("-8000")),
                Contribution("Clothing", D("-4000")),
                Contribution("Home", D("2000")),
            ),
        )
        self.assertEqual(
            result.store_changes,
            (Contribution("Store A", D("-7000")), Contribution("Store B", D("-3000"))),
        )
        self.assertEqual(
            sum((x.delta_sgd for x in result.category_changes), D(0)),
            result.delta_sgd,
        )
        self.assertEqual(
            sum((x.delta_sgd for x in result.store_changes), D(0)),
            result.delta_sgd,
        )

    def test_internal_components_not_returned_in_public_summary(self) -> None:
        output = diagnose_adjacent_months(previous(), current())
        self.assertFalse(hasattr(output, "gross"))
        self.assertFalse(hasattr(output, "discounts"))
        self.assertFalse(hasattr(output, "signed_refunds"))
        # No claim that a real principal has M04/M09 privileges.

    def test_zero_prior_baseline_is_na_not_infinity(self) -> None:
        p = fixture("2026-09", "0", "0", "0", {}, {})
        c = fixture(
            "2026-10", "50", "0", "0",
            {"New": "50"}, {"Store A": "50"},
        )
        result = diagnose_adjacent_months(p, c)
        self.assertEqual(result.delta_sgd, D("50"))
        self.assertIsNone(result.change_percent)
        self.assertEqual(result.category_changes, (Contribution("New", D("50")),))

    def test_negative_prior_revenue_percentage_is_na(self) -> None:
        p = fixture("2026-09", "0", "0", "45", {"Unassigned": "-45"}, {"A": "-45"})
        c = fixture("2026-10", "0", "0", "20", {"Unassigned": "-20"}, {"A": "-20"})
        result = diagnose_adjacent_months(p, c)
        self.assertIsNone(result.change_percent)
        self.assertEqual(result.delta_sgd, D("25"))

    def test_refund_only_month_can_have_negative_net(self) -> None:
        p = fixture("2026-09", "0", "0", "0", {}, {})
        c = fixture("2026-10", "0", "0", "45", {"Unassigned": "-45"}, {"A": "-45"})
        self.assertEqual(diagnose_adjacent_months(p, c).current_net_sgd, D("-45"))

    def test_incomplete_coverage_denied(self) -> None:
        with self.assertRaises(UnsafeEvidenceError):
            diagnose_adjacent_months(previous(), replace(current(), reporting_state="INCOMPLETE"))

    def test_stale_coverage_denied(self) -> None:
        with self.assertRaises(UnsafeEvidenceError):
            diagnose_adjacent_months(previous(), replace(current(), reporting_state="STALE"))

    def test_unknown_coverage_denied_not_treated_as_zero(self) -> None:
        with self.assertRaises(UnsafeEvidenceError):
            diagnose_adjacent_months(previous(), replace(current(), reporting_state="UNKNOWN"))

    def test_scope_mismatch_denied(self) -> None:
        with self.assertRaises(UnsafeEvidenceError):
            diagnose_adjacent_months(
                previous(), replace(current(), scope_fingerprint="OTHER_SCOPE")
            )

    def test_metric_version_mismatch_denied(self) -> None:
        with self.assertRaises(UnsafeEvidenceError):
            diagnose_adjacent_months(previous(), replace(current(), metric_version="M04-v2"))

    def test_snapshot_mismatch_denied(self) -> None:
        with self.assertRaises(UnsafeEvidenceError):
            diagnose_adjacent_months(previous(), replace(current(), snapshot_id="OTHER_SNAPSHOT"))

    def test_data_as_of_mismatch_denied(self) -> None:
        with self.assertRaises(UnsafeEvidenceError):
            diagnose_adjacent_months(previous(), replace(current(), data_as_of="DIFFERENT"))

    def test_nonadjacent_months_denied(self) -> None:
        with self.assertRaises(UnsafeEvidenceError):
            diagnose_adjacent_months(previous(), replace(current(), month="2026-12"))

    def test_bad_calendar_label_denied(self) -> None:
        with self.assertRaises(UnsafeEvidenceError):
            replace(current(), month="October 2026")

    def test_float_input_denied(self) -> None:
        with self.assertRaises(UnsafeEvidenceError):
            replace(current(), gross=100000.0)

    def test_subcent_money_denied(self) -> None:
        with self.assertRaises(UnsafeEvidenceError):
            replace(current(), gross=D("100000.005"))

    def test_wrong_category_total_denied(self) -> None:
        with self.assertRaises(UnsafeEvidenceError):
            replace(current(), categories={"Electronics": D("42000")})

    def test_wrong_store_total_denied(self) -> None:
        with self.assertRaises(UnsafeEvidenceError):
            replace(current(), stores={"Store A": D("53000")})

    def test_dimensions_cannot_change_after_validation(self) -> None:
        c = current()
        with self.assertRaises(TypeError):
            c.categories["Electronics"] = D("0")

    def test_new_and_discontinued_categories_are_outer_joined(self) -> None:
        p = fixture("2026-09", "20", "0", "0", {"Old": "20"}, {"S": "20"})
        c = fixture("2026-10", "30", "0", "0", {"New": "30"}, {"S": "30"})
        out = diagnose_adjacent_months(p, c)
        self.assertEqual(
            out.category_changes,
            (Contribution("Old", D("-20")), Contribution("New", D("30"))),
        )

    def test_unassigned_category_preserved_in_comparison(self) -> None:
        p = fixture("2026-09", "20", "0", "0", {"Unassigned": "20"}, {"S": "20"})
        c = fixture("2026-10", "0", "0", "0", {}, {})
        out = diagnose_adjacent_months(p, c)
        self.assertEqual(out.category_changes, (Contribution("Unassigned", D("-20")),))

    def test_source_mapping_copy_prevents_mutation(self) -> None:
        cats = {"C": D("10")}
        stores = {"S": D("10")}
        item = fixture("2026-09", "10", "0", "0", {"C": "10"}, {"S": "10"})
        self.assertEqual(item.categories["C"], D("10"))
        self.assertEqual(item.stores["S"], D("10"))


if __name__ == "__main__":
    unittest.main()
