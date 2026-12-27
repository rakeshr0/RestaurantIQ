import pandas as pd
import matplotlib.pyplot as plt
from pathlib import Path

base = Path(".")
output = base / "reports" / "visualizations"

output.mkdir(parents=True, exist_ok=True)

# Load datasets
sales = pd.read_csv(next(base.rglob("sales.csv")))
products = pd.read_csv(next(base.rglob("products.csv")))
reviews = pd.read_csv(next(base.rglob("customer_reviews.csv")))
wastage = pd.read_csv(next(base.rglob("wastage.csv")))

# Filter completed sales
sales = sales[
    sales["order_status"].str.lower() == "completed"
].copy()

# Connect sales and products
df = sales.merge(products, on="product_id")

# 1. Monthly Revenue
df["order_date"] = pd.to_datetime(df["order_date"])
df["month"] = df["order_date"].dt.to_period("M")

monthly = df.groupby("month")["line_total_inr"].sum()

plt.figure(figsize=(10, 5))
monthly.plot(marker="o")
plt.title("Monthly Revenue Trend")
plt.xlabel("Month")
plt.ylabel("Revenue (INR)")
plt.xticks(rotation=45)
plt.tight_layout()
plt.savefig(output / "monthly_revenue.png")
plt.close()

# 2. Top 10 Products
top = (
    df.groupby("product_name")["line_total_inr"]
    .sum()
    .nlargest(10)
    .sort_values()
)

plt.figure(figsize=(10, 6))
top.plot(kind="barh")
plt.title("Top 10 Products by Revenue")
plt.xlabel("Revenue (INR)")
plt.tight_layout()
plt.savefig(output / "top_products.png")
plt.close()

# 3. Customer Ratings
ratings = reviews["rating"].value_counts().sort_index()

plt.figure(figsize=(8, 5))
ratings.plot(kind="bar")
plt.title("Customer Rating Distribution")
plt.xlabel("Rating")
plt.ylabel("Number of Reviews")
plt.tight_layout()
plt.savefig(output / "customer_ratings.png")
plt.close()

# 4. Wastage by Reason
reason = (
    wastage.groupby("wastage_reason")[
        "estimated_wastage_cost_inr"
    ].sum().sort_values()
)

plt.figure(figsize=(10, 5))
reason.plot(kind="barh")
plt.title("Wastage Cost by Reason")
plt.xlabel("Wastage Cost (INR)")
plt.tight_layout()
plt.savefig(output / "wastage_analysis.png")
plt.close()

print("\n========== VISUALIZATION COMPLETE ==========")

for file in output.glob("*.png"):
    print("Created:", file)

print("\nTotal charts:", len(list(output.glob("*.png"))))