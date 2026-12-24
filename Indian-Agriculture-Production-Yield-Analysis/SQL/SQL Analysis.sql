----- ======================================================================= -----
-----		INDIAN AGRICULTURE PRODUCTION AND YIELD ANALYSIS PROJECT          -----
----- ======================================================================= -----


----------------------------------------------------------
----  Q1. What is the total agricultural production?  ----
----------------------------------------------------------
select sum(Production) as Total_Production
from agriculture_analysis.clean_data;


--------------------------------------------------
----  Q2. What is the total cultivated area?  ----
--------------------------------------------------
select truncate(sum(Area),2) as Total_Area
from agriculture_analysis.clean_data;


-------------------------------------------------------------
----  Q3. What is the overall area-weighted crop yield?  ----
-------------------------------------------------------------
select sum(Production)/sum(Area) as Overall_Yield
from agriculture_analysis.clean_data;


-----------------------------------------------------------------------
----  Q4. How many unique states, crops and seasons are included?  ----
-----------------------------------------------------------------------
select count(distinct State) as Total_State,
	   count(distinct Crop) as Total_Crop,
	   count(distinct Season) as Total_Season
from agriculture_analysis.clean_data;


-----------------------------------------------------------------------------
----  Q5. How has total agricultural production changed over the years?  ----
-----------------------------------------------------------------------------
select Crop_Year,sum(Production) as Total_Production
from agriculture_analysis.clean_data
group by Crop_Year order by Crop_Year;


------------------------------------------------------------------------
----  Q6. Which year recorded the highest agricultural production?  ----
------------------------------------------------------------------------
select Crop_Year,sum(Production) as Production
from agriculture_analysis.clean_data
group by Crop_Year order by Production desc limit 1;


-----------------------------------------------------------------------
----  Q7. Which are the top 10 states by agricultural production?  ----
-----------------------------------------------------------------------
select State,sum(Production) as Production
from agriculture_analysis.clean_data
group by State order by Production desc limit 10;


--------------------------------------------------------------------------
----  Q8. Which are the bottom 10 states by agricultural production?  ----
--------------------------------------------------------------------------
select State,sum(Production) as Production
from agriculture_analysis.clean_data
group by State order by Production asc limit 10;


---------------------------------------------------------
----  Q9. Which are the top 10 crops by production?  ----
---------------------------------------------------------
select Crop,sum(Production) as Production
from agriculture_analysis.clean_data
group by Crop order by Production desc limit 10;


------------------------------------------------------------------
----  Q10. Which crops have the highest area-weighted yield?  ----
------------------------------------------------------------------
select Crop,sum(Production)/sum(Area) as Highest_Yield
from agriculture_analysis.clean_data
group by Crop order by Highest_Yield desc limit 15;


--------------------------------------------------------------------------
----  Q11. Which crops contribute the most to total cultivated area?  ----
--------------------------------------------------------------------------
select Crop,sum(Area) as Total_Area
from agriculture_analysis.clean_data
group by Crop order by Total_Area desc limit 15;


----------------------------------------------------------------------
----  Q12. What are the top 5 crops by production in each state?  ----
----------------------------------------------------------------------
select *
from(select State, Crop, sum(Production) as Total_Production,
	dense_rank() over(partition by State order by sum(Production) desc) as Crop_Rank
    from agriculture_analysis.clean_data
    group by State, Crop ) as Ranked
where Crop_Rank <=5 order by State,Crop_Rank;


-------------------------------------------------------------------
----  Q13. Which states have the highest area-weighted yield?  ----
-------------------------------------------------------------------
select State,truncate(sum(Production)/sum(Area),4) as Highest_Yield
from agriculture_analysis.clean_data
group by State order by Highest_Yield desc;


---------------------------------------------------------------------------
----  Q14. Which agricultural seasons contribute the most production?  ----
---------------------------------------------------------------------------
select Season,sum(Production) as Total_Production
from agriculture_analysis.clean_data
group by Season order by Total_Production desc;


------------------------------------------------------------------------
----  Q15. How does crop production change across different years?  ----
------------------------------------------------------------------------
select Crop,Crop_Year,sum(Production) as Total_Production
from agriculture_analysis.clean_data
group by Crop,Crop_Year order by Crop,Crop_Year;


-------------------------------------------------------------------------
----  Q16. What is the year-over-year production growth percentage?  ----
-------------------------------------------------------------------------
select Crop_Year,Total_Production,
	   lag(Total_Production) over(order by Crop_Year) as Previous_Production,
       round( (Total_Production - lag(Total_Production) over(order by Crop_Year)) /
			  nullif(lag(Total_Production) over(order by Crop_Year),0) *100,2
			) as Growth_Percentage
from(select Crop_Year,sum(Production) as Total_Production
	 from agriculture_analysis.clean_data
     group by Crop_Year) as Yearly_Production
order by Crop_Year;


------------------------------------------------------------------------------------------------------------------
----  Q17. Which crops experienced the highest production growth between the first and last available years?  ----
------------------------------------------------------------------------------------------------------------------
with 
CropYearly as (select Crop,Crop_Year,sum(Production) as Total_Production
			   from agriculture_analysis.clean_data
			   group by Crop,Crop_Year),
CropGrowth as(select distinct Crop,
				first_value(Crop_Year) over w as First_Year,
				last_value(Crop_Year) over w as Last_Year,
				first_value(Total_Production) over w as First_Production,
				last_value(Total_Production) over w as Last_Production
			  from CropYearly
              window w as(partition by Crop order by Crop_Year rows between unbounded preceding and unbounded following)
              )
select * ,round((Last_Production - First_Production)/ nullif(First_Production,0) * 100,2) as Growth_Percentage
from CropGrowth
order by Growth_Percentage desc;


--------------------------------------------------------------------------------------------------
----  Q18. Which states experienced a decline in production compared with the previous year?  ----
--------------------------------------------------------------------------------------------------
with Comparison as(select State,Crop_Year,sum(Production) as Total_Production,
						lag(sum(Production)) over(partition by State order by Crop_Year) as Previous_Production
				   from agriculture_analysis.clean_data
				   group by State,Crop_Year)
select *
from Comparison
where Total_Production < Previous_Production order by State,Crop_Year;


---------------------------------------------------------------------
----  Q19. Which crop and season combination produces the most?  ----
---------------------------------------------------------------------
select Crop,Season,sum(Production) as Total_Production
from agriculture_analysis.clean_data
group by Crop,Season order by Total_Production desc;


-----------------------------------------------------------------------
----  Q20. How does annual rainfall vary across states and years?  ----
-----------------------------------------------------------------------
select distinct State,Crop_Year,Annual_Rainfall
from agriculture_analysis.clean_data
order by State,Crop_Year;


----------------------------------------------------------------------------------
----  Q21. What is the relationship between fertilizer usage and crop yield?  ----
----------------------------------------------------------------------------------
select 
	case
        when Fertilizer < 100000 then "Low"
        when Fertilizer < 10000000 then "Medium"
		else "High"
	end as Fertilizer_Level,
    count(*) as Total_Record,
    round(avg(Yield)) as Average_Yield
from agriculture_analysis.clean_data
group by Fertilizer_Level order by Average_Yield desc;


---------------------------------------------------------------------------------
----  Q22. What is the relationship between pesticide usage and crop yield?  ----
---------------------------------------------------------------------------------
select 
	case
        when Pesticide < 500 then "Low"
        when Pesticide < 15000 then "Medium"
		else "High"
	end as Pesticide_Level,
    count(*) as Total_Record,
    round(avg(Yield)) as Average_Yield
from agriculture_analysis.clean_data
group by Pesticide_Level order by Average_Yield desc;


----------------------------------------------------------------------
----  Q23. How does rainfall level relate to average crop yield?  ----
----------------------------------------------------------------------
select 
	case 
		when Annual_Rainfall < 900 then "Low Rainfall"
        when Annual_Rainfall < 3000 then "Medium Rainfall"
		else "High Rainfall"
	end as Rainfall_Level,
    count(*) as Total_Records,
    round(avg(Yield)) as Average_Yield
from agriculture_analysis.clean_data
group by Rainfall_Level;


----------------------------------------------------------------
----  Q24. Which states have the highest average rainfall?  ----
----------------------------------------------------------------
select State,round(avg(Annual_Rainfall)) as Average_Rainfall
from(select distinct State,Crop_Year,Annual_Rainfall
from agriculture_analysis.clean_data) as StateRainfall
group by State order by Average_Rainfall desc;


------------------------------------------------------------------------------
----  Q25. Which states have the highest fertilizer and pesticide usage?  ----
------------------------------------------------------------------------------
select State, round(sum(Fertilizer),2) as Highest_Fertilizer, round(sum(Pesticide),2) as Highest_Pesticide
from agriculture_analysis.clean_data
group by State order by Highest_Fertilizer desc, Highest_Pesticide desc;
