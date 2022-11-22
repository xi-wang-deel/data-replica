select id, count(1)
from raw.SALESFORCE.EVENT
group by 1
having count(1) > 1;

select type, count(1), min(DURATION_IN_MINUTES), max(DURATION_IN_MINUTES), avg(DURATION_IN_MINUTES), median(DURATION_IN_MINUTES)
from raw.SALESFORCE.EVENT
group by 1
order by 2 desc;

select *
from raw.SALESFORCE.EVENT
where IS_DELETED = false
limit 100;

select *
from DEV_TRANSFORMATION.DBT_SALESFORCE.stg_salesforce_events
where event_id = '00U6Q00000rD530UAC';


------------------------------------------------------------------------------------------------------------
select type, count(1), min(CALL_DURATION_IN_SECONDS/60), max(CALL_DURATION_IN_SECONDS/60), avg(CALL_DURATION_IN_SECONDS/60), median(CALL_DURATION_IN_SECONDS/60)
from raw.SALESFORCE.TASK
group by 1
order by 2 desc;



select activity_category, activity_type, activity_subtype, count(1),
        min(DURATION_IN_MINUTES), max(DURATION_IN_MINUTES), avg(DURATION_IN_MINUTES), median(DURATION_IN_MINUTES)
from DEV_TRANSFORMATION.DBT_SALESFORCE.stg_salesforce_activities
group by 1,2,3
order by 1 asc, 4 desc;


select owner_id, count(distinct activity_category), count(1)
from DEV_TRANSFORMATION.DBT_SALESFORCE.stg_salesforce_activities
where duration_in_minutes > 0
group by 1
having count(1) < 200 and count(distinct activity_category) = 2
order by 3 desc;

select act.activity_id, act.unique_activity_key, act.activity_category, act.what_id, act.activity_type,
       to_char(created_date, 'YYYY-MM-DD') dd, created_date, duration_in_minutes,
       dateadd(minute, coalesce(duration_in_minutes, 0), created_date) as end_date,
       lag(end_date) over(partition by owner_id, what_id order by created_date) prev_end_date,
       timestampdiff(minute, prev_end_date, created_date) as gap_in_minutes,

       prev_end_date_for_owner_and_what, gap_in_minutes_between_activities
from DEV_TRANSFORMATION.DBT_SALESFORCE.stg_salesforce_activities act
where owner_id = '0056Q000007YpnoQAC'
--and dd = '2022-08-11'
order by owner_id, what_id, dd, created_date;


select *
from DEV_TRANSFORMATION.DBT_SALESFORCE.stg_salesforce_activities act
limit 100;


select *
from DEV_ANALYTICS.DBT_SALES.salesforce_activities act
limit 100;