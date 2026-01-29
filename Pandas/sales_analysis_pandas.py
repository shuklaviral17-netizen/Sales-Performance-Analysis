import pandas as pd
import numpy as np

# Load dataset
df = pd.read_csv(
    r"C:\Users\ADMIN\OneDrive\Desktop\Sales Performance Analysis\Data Folder\Sales Dataset.csv"
)

print(df.head())
print(df.info())

# 2.Handle missing values & data cleaning

# Check missing values
print(df.isnull().sum())

# Drop rows where Amount is missing
df = df.dropna(subset=['Amount'])

# Convert Order Date to datetime
df['Order Date'] = pd.to_datetime(df['Order Date'])

# Remove duplicate rows
df = df.drop_duplicates()

print("After cleaning:")
print(df.isnull().sum())

# 3.Analyze total sales per customer

sales_per_customer = (
    df.groupby('CustomerName')['Amount']
    .sum()
    .reset_index()
    .sort_values(by='Amount', ascending=False)
)

print("Total sales per customer:")
print(sales_per_customer.head(10))

# 4.Calculate moving average sales per month

monthly_sales = (
    df.groupby('Year-Month')['Amount']
    .sum()
    .reset_index()
    .sort_values('Year-Month')
)

# 3-month moving average
monthly_sales['moving_avg_3_months'] = (
    monthly_sales['Amount']
    .rolling(window=3)
    .mean()
)

print("Monthly sales with moving average:")
print(monthly_sales)

# 5. Segment customers based on total spending

customer_total = (
    df.groupby('CustomerName')['Amount']
    .sum()
    .reset_index()
)

customer_total['spending_segment'] = pd.qcut(
    customer_total['Amount'],
    q=3,
    labels=['Low', 'Medium', 'High']
)

print("Customer segmentation:")
print(customer_total.head())

# 6.Calculate product return rate

if 'Return' in df.columns:
    return_rate = (
        df[df['Return'] == 'Yes']
        .groupby('Sub-Category')
        .size() /
        df.groupby('Sub-Category').size()
    ) * 100

    print("Product return rate:")
    print(return_rate)
else:
    print("Return data not available in this dataset.")

# 7.Identify top 10 customers by lifetime value

top_10_customers = (
    customer_total
    .sort_values(by='Amount', ascending=False)
    .head(10)
)

print("Top 10 customers by lifetime value:")
print(top_10_customers)

# 8. Save results

sales_per_customer.to_csv("sales_per_customer.csv", index=False)
monthly_sales.to_csv("monthly_sales_with_moving_avg.csv", index=False)
customer_total.to_csv("customer_segmentation.csv", index=False)
top_10_customers.to_csv("top_10_customers_ltv.csv", index=False)
