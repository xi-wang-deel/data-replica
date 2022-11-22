select _file, to_char(_fivetran_synced, 'YYYY-MM-DD HH') synced_on,  count(1) total_rows, sum(conversations_total),
       round(avg(avg_overall_reply_time_with_business_hours_seconds)) avg_overall_reply_time_with_business_hours_seconds,
       round(avg(avg_overall_reply_time_no_business_hours_seconds)) avg_overall_reply_time_no_business_hours_seconds
from raw.email_ingestor.time_to_reply_emails
where email != 'Company Overall'
group by 1,2
order by 1 desc;

select * from raw.email_ingestor.time_to_reply_emails
where _file = 'Daily Report - Looker Ingest1668852316.csv';

delete from raw.email_ingestor.time_to_reply_emails where _file = 'Daily Report - Looker Ingest1668852316.csv';
