import pandas as pd, numpy as np
rng = np.random.default_rng(42)

# --- equipment master: 36 assets ---
areas = {"Blast Furnace": ["Cooling Pump", "Blower", "Stove Valve"],
         "Hot Strip Mill": ["Roller Motor", "Gearbox", "Descaler Pump"],
         "Sinter Plant": ["Conveyor", "Crusher", "Fan"],
         "Coke Oven": ["Pusher Car", "Gas Fan", "Quench Pump"]}
rows, i = [], 1
for area, types in areas.items():
    for t in types:
        for _ in range(3):
            rows.append((f"EQ{i:03d}", f"{t} {i}", t, area,
                         int(rng.integers(2005, 2022))))
            i += 1
equipment = pd.DataFrame(rows, columns=["equipment_id", "name", "type", "area", "install_year"])

# --- PATTERN 1: older assets fail more often ---
w = (2024 - equipment.install_year).values.astype(float)
# --- PATTERN 2: one "problem asset" fails 5x more ---
bad_id = "EQ005"
w[equipment.equipment_id == bad_id] *= 5
w = w / w.sum()

n = 3000
causes = {"Bearing wear": 0.28, "Lubrication failure": 0.20, "Overheating": 0.15,
          "Electrical fault": 0.12, "Seal leakage": 0.10, "Misalignment": 0.08,
          "Operator error": 0.04, "Sensor fault": 0.03}
log = pd.DataFrame({
    "equipment_id": rng.choice(equipment.equipment_id, n, p=w),
    "event_date": pd.Timestamp("2024-01-01") + pd.to_timedelta(rng.integers(0, 730, n), unit="D"),
    "failure_cause": rng.choice(list(causes), n, p=list(causes.values())),
    "maintenance_type": rng.choice(["Corrective", "Preventive", "Predictive"], n, p=[0.6, 0.3, 0.1]),
})
log = log.merge(equipment[["equipment_id", "area"]], on="equipment_id")

# --- PATTERN 3: summer overheating spike (Apr-Jun) in hot areas ---
hot = log.area.isin(["Blast Furnace", "Coke Oven"]) & log.event_date.dt.month.isin([4, 5, 6])
flip = hot & (rng.random(len(log)) < 0.45)
log.loc[flip, "failure_cause"] = "Overheating"

# --- PATTERN 4: the problem asset is mostly bearing failures ---
bad = (log.equipment_id == bad_id) & (rng.random(len(log)) < 0.7)
log.loc[bad, "failure_cause"] = "Bearing wear"

# --- PATTERN 5: corrective repairs take longest, predictive shortest ---
mult = log.maintenance_type.map({"Corrective": 1.5, "Preventive": 0.5, "Predictive": 0.4})
log["downtime_hrs"] = np.round(rng.gamma(2.0, 2.5, len(log)) * mult, 1)
log["repair_cost_inr"] = np.round(rng.gamma(3.0, 12000, len(log)) * mult, 0)

log = log.drop(columns="area").sort_values("event_date").reset_index(drop=True)
log.insert(0, "event_id", range(1, len(log) + 1))

equipment.to_csv("equipment.csv", index=False)
log.to_csv("maintenance_log.csv", index=False)

# --- quick sanity check ---
print(equipment.shape, log.shape)
print(log.equipment_id.value_counts().head(3))
print(log.failure_cause.value_counts().head(3))