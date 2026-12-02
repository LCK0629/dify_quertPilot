"""Offline reference arithmetic for a revenue-decline *design fixture*.

Not a production query engine. No SQL, database, filesystem, network, LLM,
user authentication, authorization, or access to business data is performed.

Input aggregates are ASSUMED to have been calculated from fully authorized,
final, consistently scoped evidence. This module cannot verify that trust
boundary; do not call it from an API until the separate Development GO.
"""

from __future__ import annotations

import re
from dataclasses import dataclass
from datetime import date
from decimal import Decimal
from types import MappingProxyType
from typing import Literal, Mapping

CENT = Decimal("0.01")
ReportingState = Literal["FINAL", "INCOMPLETE", "UNKNOWN", "STALE"]


class UnsafeEvidenceError(ValueError):
    """Cannot produce a trustworthy numerical diagnostic from these inputs."""


def _money(value: Decimal) -> None:
    # Floats and partial cents are rejected rather than silently rounded.
    if (
        not isinstance(value, Decimal)
        or not value.is_finite()
        or value != value.quantize(CENT)
    ):
        raise UnsafeEvidenceError("Invalid exact-cent monetary input")


def _month(value: str) -> date:
    if not re.fullmatch(r"\d{4}-(0[1-9]|1[0-2])", value):
        raise UnsafeEvidenceError("Use a YYYY-MM calendar-month label")
    return date.fromisoformat(value + "-01")


@dataclass(frozen=True)
class ReferenceMonth:
    """A *hypothetical* pre-aggregated month, not a database access grant."""

    month: str
    gross: Decimal                    # M01
    discounts: Decimal                # M02
    signed_refunds: Decimal           # M03, signed refund/reversal events
    categories: Mapping[str, Decimal] # M04 by category-at-sale, Unassigned included
    stores: Mapping[str, Decimal]     # M04 by store, scoped consistently
    metric_version: str
    scope_fingerprint: str            # equality check ONLY; not authorization
    snapshot_id: str
    data_as_of: str
    reporting_state: ReportingState

    def __post_init__(self) -> None:
        _month(self.month)
        for value in (self.gross, self.discounts, self.signed_refunds):
            _money(value)
        if self.gross < 0 or self.discounts < 0 or self.discounts > self.gross:
            raise UnsafeEvidenceError("Inconsistent gross/discount values")
        for key in ("metric_version", "scope_fingerprint", "snapshot_id", "data_as_of"):
            if not getattr(self, key):
                raise UnsafeEvidenceError("Missing required comparison provenance")
        if self.reporting_state not in ("FINAL", "INCOMPLETE", "UNKNOWN", "STALE"):
            raise UnsafeEvidenceError("Invalid reporting state")

        # Copy to prevent callers mutating the already-validated partitions.
        for name in ("categories", "stores"):
            original = getattr(self, name)
            if any(not isinstance(k, str) or not k.strip() for k in original):
                raise UnsafeEvidenceError("Invalid dimension identifier")
            values = dict(original)
            for amount in values.values():
                _money(amount)
            object.__setattr__(self, name, MappingProxyType(values))

        # Both additive breakdowns must independently reconcile, including
        # positive offsets, zero-activity categories and Unassigned.
        if sum(self.categories.values(), Decimal(0)) != self.net:
            raise UnsafeEvidenceError("Category totals do not reconcile")
        if sum(self.stores.values(), Decimal(0)) != self.net:
            raise UnsafeEvidenceError("Store totals do not reconcile")

    @property
    def net(self) -> Decimal:
        # M04; negative revenue remains negative in refund-only periods.
        return self.gross - self.discounts - self.signed_refunds


@dataclass(frozen=True)
class Contribution:
    dimension_id: str
    delta_sgd: Decimal


@dataclass(frozen=True)
class ReferenceDiagnosis:
    """Numerical change ONLY. Never a causal explanation or proof of access."""

    prior_month: str
    current_month: str
    prior_net_sgd: Decimal
    current_net_sgd: Decimal
    delta_sgd: Decimal
    change_percent: Decimal | None
    category_changes: tuple[Contribution, ...]
    store_changes: tuple[Contribution, ...]
    metric_version: str
    snapshot_id: str
    data_as_of: str


def _contributions(
    prior: Mapping[str, Decimal], current: Mapping[str, Decimal]
) -> tuple[Contribution, ...]:
    rows = [
        Contribution(key, current.get(key, Decimal(0)) - prior.get(key, Decimal(0)))
        for key in prior.keys() | current.keys()
    ]
    # Largest losses first, then increases, stable tie-break.
    return tuple(sorted(rows, key=lambda x: (x.delta_sgd, x.dimension_id)))


def diagnose_adjacent_months(
    previous: ReferenceMonth, current: ReferenceMonth
) -> ReferenceDiagnosis:
    """Compute M04, M08 and the approved store/category M09 breakdown.

    Fails closed on incomplete, stale or inconsistent data. An independent
    trusted gateway MUST authorize and prepare inputs before real-world use.
    """
    if previous.reporting_state != "FINAL" or current.reporting_state != "FINAL":
        raise UnsafeEvidenceError("Evidence is incomplete or not final")
    p = _month(previous.month)
    c = _month(current.month)
    expected = date(p.year + (p.month == 12), p.month % 12 + 1, 1)
    if c != expected:
        raise UnsafeEvidenceError("Comparison requires adjacent complete months")
    for attr in ("metric_version", "scope_fingerprint", "snapshot_id", "data_as_of"):
        if getattr(previous, attr) != getattr(current, attr):
            raise UnsafeEvidenceError("Incompatible comparison provenance")

    delta = current.net - previous.net
    percent = (Decimal(100) * delta / previous.net) if previous.net > 0 else None
    by_category = _contributions(previous.categories, current.categories)
    by_store = _contributions(previous.stores, current.stores)
    if sum((x.delta_sgd for x in by_category), Decimal(0)) != delta:
        raise UnsafeEvidenceError("Category change does not reconcile")
    if sum((x.delta_sgd for x in by_store), Decimal(0)) != delta:
        raise UnsafeEvidenceError("Store change does not reconcile")

    return ReferenceDiagnosis(
        prior_month=previous.month,
        current_month=current.month,
        prior_net_sgd=previous.net,
        current_net_sgd=current.net,
        delta_sgd=delta,
        change_percent=percent,
        category_changes=by_category,
        store_changes=by_store,
        metric_version=current.metric_version,
        snapshot_id=current.snapshot_id,
        data_as_of=current.data_as_of,
    )
