SET GLOBAL local_infile = 1;
SHOW VARIABLES LIKE 'local_infile';
USE sales_analysis;
SHOW TABLES;
DESCRIBE sales_data;
SELECT * FROM sales_data LIMIT 10;

LOAD DATA LOCAL INFILE
'C:/Users/ADMIN/OneDrive/Desktop/Sales Performance Analysis/Data Folder/Sales Dataset.csv'
INTO TABLE sales_data
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(`Order ID`, Amount, Profit, Quantity, Category, `Sub-Category`,
 PaymentMode, @OrderDate, CustomerName, State, City, `Year-Month`)
SET
`Order Date` = STR_TO_DATE(@OrderDate, '%Y-%m-%d');

SELECT * FROM sales_data LIMIT 10;
#check total rows 
SELECT COUNT(*) AS total_rows FROM sales_data;

#check data range
SELECT 
    MIN(`Order Date`) AS start_date,
    MAX(`Order Date`) AS end_date
FROM sales_data;

#check NULL values
SELECT
    SUM(`Order ID` IS NULL) AS null_order_id,
    SUM(Amount IS NULL) AS null_amount
FROM sales_data;

# Sales by category
SELECT Category, SUM(Amount) AS total_sales
FROM sales_data
GROUP BY Category
ORDER BY total_sales DESC;

#Sales by Sub-category
SELECT `Sub-Category`, SUM(Amount) AS total_sales
FROM sales_data
GROUP BY `Sub-Category`
ORDER BY total_sales DESC;

#Monthly sales trend
SELECT `Year-Month`, SUM(Amount) AS monthly_sales
FROM sales_data
GROUP BY `Year-Month`
ORDER BY `Year-Month`;

# Daily sales trend
SELECT `Order Date`, SUM(Amount) AS daily_sales
FROM sales_data
GROUP BY `Order Date`
ORDER BY `Order Date`;

# Profit by category
SELECT Category, SUM(Profit) AS total_profit
FROM sales_data
GROUP BY Category
ORDER BY total_profit DESC;

# Loss-making products
SELECT `Sub-Category`, SUM(Profit) AS total_profit
FROM sales_data
GROUP BY `Sub-Category`
HAVING total_profit < 0
ORDER BY total_profit;

# Top customers by revenue
SELECT CustomerName, SUM(Amount) AS total_spent
FROM sales_data
GROUP BY CustomerName
ORDER BY total_spent DESC
LIMIT 10;

# Sales by State
SELECT State, SUM(Amount) AS total_sales
FROM sales_data
GROUP BY State
ORDER BY total_sales DESC;

#Sales by City
SELECT City, SUM(Amount) AS total_sales
FROM sales_data
GROUP BY City
ORDER BY total_sales DESC
LIMIT 10;

#Rank sub-categories by sales
SELECT 
    Category,
    `Sub-Category`,
    SUM(Amount) AS total_sales,
    RANK() OVER (PARTITION BY Category ORDER BY SUM(Amount) DESC) AS rank_in_category
FROM sales_data
GROUP BY Category, `Sub-Category`;

# PERFORMANCE OPTIMIZATION (PRO LEVEL)
CREATE INDEX idx_order_date ON sales_data(`Order Date`);
CREATE INDEX idx_category ON sales_data(Category);
CREATE INDEX idx_state ON sales_data(State);



