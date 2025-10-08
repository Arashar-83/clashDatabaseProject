# Normalization Notes (3NF)

This repository includes a Persian write‑up with schema explanation and normalization proof (to 3NF) in `docs/نرمال سازی و توضیحات کد ها.docx`.

Quick summary:
- All base entities (`User`, `Building`, `Troop`, `Attack`) have single‑attribute primary keys.
- Junctions (`UserTroop`) use a composite primary key `(UserID, TroopID)`.
- No partial/ transitive dependencies in non‑key attributes, so tables are in **3NF**.
- Additional analytics tables (`UpgradeHistory`, `AttackTroopUsage`, `AttackDestroyedBuildings`) are designed to avoid update anomalies by separating many‑to‑many relationships.