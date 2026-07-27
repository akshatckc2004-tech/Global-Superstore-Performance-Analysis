-- Use project_1;
-- Can you give me a list of all orders that were flagged with a 'Critical' Order Priority, but took more than 3 days to deliver?
SELECT * FROM global_superstore2
WHERE `Delivery Time` > 3 AND  `Order Priority` = "Critical";

-- Who are the top 10 customers based on a single purchase? Show me the Customer Name, City, Country, and the total Sales amount for those specific orders.
SELECT `Customer Name`, City, Country,Quantity, sum(Sales) as Total_Order_Sales FROM global_superstore2
GROUP BY 
    `Order ID`, 
    `Customer Name`, 
    `City`, 
    `Country`,
    `Quantity`
ORDER BY 
    Total_Order_Sales DESC
LIMIT 10;

-- I need a breakdown of Total Sales, Total Profit, and the Average Discount given for each Product Category. Which category is our most profitable?
SELECT `Category`,
 SUM(Sales)AS Total_Sales,
 SUM(Profit) AS Total_Profit,
 AVG(Discount) AS Average_Discount
FROM global_superstore2
GROUP BY `Category`
ORDER BY Total_Profit DESC;

-- Are there any Sub-Categories where we have sold more than $100,000 in total, but we are actually losing money (Total Profit is less than $0)
SELECT `Sub-Category`, SUM(Sales) AS Total_Sales, SUM(Profit) AS Total_Profit FROM global_superstore2
GROUP BY `Sub-Category`
HAVING SUM(Profit) < 0 AND SUM(Sales) > 100000;

-- What is the average Delivery Time for each Ship Mode (Same Day, First Class, etc.)? Are we actually delivering 'Same Day' orders on the same day
SELECT `Ship Mode`, AVG(`Delivery Time`) AS Average_Delivery_Time FROM global_superstore2
GROUP BY `Ship Mode`
ORDER BY Average_Delivery_Time ASC; #"The warehouse is largely succeeding at its Same-Day shipping promise, maintaining an average turnaround of 0.14 days. However, this indicates an approximate 14% failure rate where Same-Day orders are slipping into next-day fulfillment. I recommend investigating whether these slips occur during specific high-volume months or late-in-the-day order times."

-- I want to reward our best customers. Can you find the single top-spending customer (by total Sales) in each of our Markets (US, APAC, EU, etc.)?
WITH Ranked_Customers AS (
    SELECT 
        `Customer ID`, 
        `Customer Name`, 
        `Market`, 
        SUM(`Sales`) AS Total_Sales, 
        -- Rank them by their TOTAL sales, not just 'Sales'
        RANK() OVER(PARTITION BY `Market` ORDER BY SUM(`Sales`) DESC) AS Customer_Rank
    FROM 
        global_superstore2
    GROUP BY 
        `Market`, 
        `Customer ID`, 
        `Customer Name`
)

-- Now query FROM the CTE you just built above
SELECT 
    `Market`, 
    `Customer ID`, 
    `Customer Name`, 
    CONCAT('$', FORMAT(Total_Sales, 2)) AS Top_Sales_Amt
FROM 
    Ranked_Customers
WHERE 
    Customer_Rank = 1;