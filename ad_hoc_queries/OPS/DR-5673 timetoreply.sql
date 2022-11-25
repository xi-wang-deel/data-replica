select _file, to_char(_fivetran_synced, 'YYYY-MM-DD HH') synced_on,  count(1) total_rows, sum(conversations_total),
       round(avg(avg_overall_reply_time_with_business_hours_seconds)) avg_overall_reply_time_with_business_hours_seconds,
       round(avg(avg_overall_reply_time_no_business_hours_seconds)) avg_overall_reply_time_no_business_hours_seconds
from raw.email_ingestor.time_to_reply_emails
where email = 'carlos.quesada@deel.com'
group by 1,2
order by 1 desc;

select _file,
       email,
       AVG_OVERALL_REPLY_TIME_WITH_BUSINESS_HOURS_, AVG_OVERALL_REPLY_TIME_WITH_BUSINESS_HOURS_SECONDS,
       AVG_FIRST_REPLY_TIME_WITH_BUSINESS_HOURS_, AVG_FIRST_REPLY_TIME_WITH_BUSINESS_HOURS_SECONDS,
       AVG_TIME_TO_FORWARD_WITH_BUSINESS_HOURS_, AVG_TIME_TO_FORWARD_WITH_BUSINESS_HOURS_SECONDS
from raw.email_ingestor.time_to_reply_emails
where email = 'georg.primetshofer@deel.com'
order by 1 asc;


--delete from raw.email_ingestor.time_to_reply_emails where _file = 'Daily Report - Looker Ingest1668852316.csv';

select *
from DEV_TRANSFORMATION.dbt_success.int_timetoreply;

select *
from ANALYTICS.dbt_success.time_to_reply
where email = 'carlos.quesada@deel.com'
order by 1 desc;
