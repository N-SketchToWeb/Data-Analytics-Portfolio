----- ======================================================================= -----
-----			SUPERSTORE PROFIT AND SALES ANALYSIS PROJECT                  -----
----- ======================================================================= -----


---------------------------------------------------------------------
--- Q1. What are total sales, total profit, and total quantity sold?
---------------------------------------------------------------------
select sum(Sales) as Total_Sales,
	   truncate(sum(Profit),3) as Total_Profit,
       sum(Quantity) as Total_Quantity_Sold
from superstore.sales_profit_analysis;


------------------------------------------------------------------------------------
--- Q2. Which geographical regions contribute the most to overall sales and profit?
------------------------------------------------------------------------------------
select Region,sum(Sales) as Total_Sales,sum(Profit) as Total_Profit
from superstore.sales_profit_analysis 
group by Region order by Total_Sales, Total_Profit desc;


--------------------------------------------------------------------------------------------
--- Q3.Which product category generates the highest sales revenue, profit and quantity sold?
--------------------------------------------------------------------------------------------
select Category,sum(Sales) as Sales_Revenue,sum(Profit) as Profit, sum(Quantity) as Quantity_Sold
from superstore.sales_profit_analysis
group by Category order by Profit desc limit 1; 


---------------------------------------------------------------------------------
--- Q4. Which customer segment contributes the most to overall sales and profit?
---------------------------------------------------------------------------------
select Segment,sum(Sales) as Sales,sum(Profit) as Profit
from superstore.sales_profit_analysis
group by Segment order by Sales desc limit 1;


-----------------------------------------------------------------------------------------------------------------
--- Q5. Which shipping mode is most frequently used, and how much sales revenue does each shipping mode generate?
-----------------------------------------------------------------------------------------------------------------
select Ship_Mode,sum(Sales) as Sales_Revenue,count(distinct Order_ID) as No_of_orders
from superstore.sales_profit_analysis
group by Ship_Mode order by No_of_orders desc;


--------------------------------------------------------------------------------------------------------
--- Q6. How do sales and profit vary across different months, and which month records the highest sales?
--------------------------------------------------------------------------------------------------------
select monthname(Order_Date) as Month_Name,sum(Sales) as Sales,sum(Profit) as Profit
from superstore.sales_profit_analysis
group by month(Order_Date),Month_Name;


---------------------------------------------------------------------------
--- Q7. Which are the top 10 products generating the highest sales revenue?
---------------------------------------------------------------------------
select Product_Name,sum(Sales) as Sales_Revenue
from superstore.sales_profit_analysis
group by Product_Name order by Sales_Revenue desc limit 10;


----------------------------------------------------------------------------
--- Q8. Who are the top 10 customers contributing the highest sales revenue?
----------------------------------------------------------------------------
select Customer_Name,sum(Sales) as Sales_Revenue
from superstore.sales_profit_analysis
group by Customer_Name order by Sales_Revenue desc limit 10;


---------------------------------------------------------------------------------------
--- Q9. Which products generate an overall financial loss, based on their total profit?
---------------------------------------------------------------------------------------
select Product_Name,sum(Profit) as Total_Profit
from superstore.sales_profit_analysis
group by Product_Name having sum(Profit) < 0;


-----------------------------------------------------------------------------------------------------------
--- Q10. How do discounts vary across product categories, and what is their relationship with total profit?
-----------------------------------------------------------------------------------------------------------
select Category,round(avg(Discount)*100,2) as Average_Discount_Percentage,sum(Profit) as Total_Profit
from superstore.sales_profit_analysis
group by Category order by Average_Discount_Percentage desc;


---------------------------------------------------------------------------
--- Q11 Which are the top 10 states contributing the highest sales revenue?
---------------------------------------------------------------------------
select State,sum(Sales) as Total_Sales
from superstore.sales_profit_analysis
group by State order by Total_Sales desc limit 10;


-------------------------------------------------------------------------------------
--- Q12. Which product sub-categories generate the highest and lowest profit margins?
-------------------------------------------------------------------------------------
with Profit_Margin as (
    select
        Sub_Category,
        ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) AS Profit_Margin
    from superstore.sales_profit_analysis
    group by Sub_Category
)
select
    Sub_Category,
    Profit_Margin,
    case
        when Profit_Margin = max(Profit_Margin) over() then 'Highest Profit Margin'
		when Profit_Margin = min(Profit_Margin) over() then 'Lowest Profit Margin'
    end as Result
from profit_margin
where Profit_Margin = (select max(Profit_Margin) from profit_margin) or
      Profit_Margin = (select min(Profit_Margin) from profit_margin);


-------------------------------------------------------------------
--- Q13. How does the number of orders vary across different years?
-------------------------------------------------------------------
select year(Order_Date) as Order_Year,count(distinct Order_ID) as Total_Orders
from superstore.sales_profit_analysis
group by Order_Year ;


----------------------------------------------------------------------------------------------
--- Q14. Within each product category, which are the top 3 products ranked by total sales?
----------------------------------------------------------------------------------------------
select *
from (select Category,Product_Name,sum(Sales) as Total_Sales,
			 dense_rank() over( partition by Category order by sum(Sales) desc) as Sales_Rank
	  from superstore.sales_profit_analysis 
      group by Category,Product_Name ) as Ranked
where Sales_Rank <=3 order by Category,Sales_Rank;


---------------------------------------------------------------------------------------------
--- Q15. What percentage of overall sales revenue is contributed by each geographical region?
---------------------------------------------------------------------------------------------
select Region,sum(Sales) as Total_Sales, round((sum(Sales)*100/(select sum(Sales) from superstore.sales_profit_analysis )),2) as Sales_Percentage
from superstore.sales_profit_analysis
group by Region order by Total_Sales desc;


