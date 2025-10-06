# Activity Models


## What are activity models? 
- Activity models are intermediate models designed to aggregate activity information for a specific object over a defined timeframe.
- For instance, the model `int_hris_profile_monthly` contains data about HRIS profiles that were generated within a specific month.
- These models are managed by the data platform team.


## How should they be used?
- The primary purpose of these models is to perform computationally intensive aggregations that can be reused in downstream applications. 
- The objective is to compute these aggregations only once and utilize them as a reliable source of truth in subsequent models. 
- When creating or refactoring models in the intermediate or analytics layer, if you require aggregated information for a particular object at a specified time granularity, consider searching the `activity_models` directory, as the aggregation may already be available. 
- If you cannot find the specific information in an existing activity model, please submit a pull request to update it.
 


## How are these models built?
- Activity models are defined in the transformation layer and materialized in the `TRANSFORMATION.CORE` schema. 
- Materialization should be either in table format or incremental, based on performance considerations. 
- Currently accepted time granularities are daily and monthly. 
- The unique key for these models should consist of the object identifier and the time granularity.



## Frequent model structure
- **Date Base CTE**: Using the int_date model, declare a CTE that generates dates at the required granularity (daily or monthly). 
  ```
    select distinct date_trunc(month, date) as date
    from {{ ref('int_date') }}
    where date <= current_date()
  ```
- **CTE at Object X Date Granularity**: This CTE aggregates information between a specified start/minimum/first date and an end/maximum/last date for the designated object. 
- **Object X Date Spline CTE**: Join the previous CTE with the date base CTE on the date condition to create one row per day/month between the start/minimum/first date and the end/maximum/last date. 
- **Final CTE**: This CTE is used to perform various joins that do not alter the granularity; at this stage, there should be no additional aggregation
