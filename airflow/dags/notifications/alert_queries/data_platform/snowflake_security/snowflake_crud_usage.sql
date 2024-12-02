with query_text_cleaned as (
    /* remove text from query text object to more easily parse */
    select
        *,
        trim(replace(replace(replace(regexp_replace(replace(lower(query_text), 'if exists ', ''), '["()]', ''),'identifier', ''), ';', ''),'''')) as query_text_cleaned
    from raw.security_monitoring.admin_account_usage_query_history_archive
),

snowflake_users as (
    select
        name as user_name,
        lower(email) as user_email
    from raw.security_monitoring.users_active
),

deel_org_chart as (
    select
        lower(deel_work_email) as deel_work_email,
        slack_user_id
    from analytics.data_internal.dim_deel_org_chart_relationships
),

queries_parsed as (
    /* utilize case statements to parse and enrich query type and object references in the CRUD statement.
       parse the object reference to assign database, schema, and table */
    select
        query_id,
        query_text_cleaned.user_name,
        user_email,
        slack_user_id,
        database_name,
        schema_name,
        role_name,
        execution_status,
        query_text,
        query_text_cleaned,
        case
            when query_type = 'DROP'
                then upper(split_part(query_text_cleaned, ' ', 1)) || ' ' || upper(split_part(query_text_cleaned, ' ', 2))
            else query_type
        end as query_type_enriched,
        case
            when query_type = 'DROP' then split_part(query_text_cleaned, ' ', 3)
            when query_type = 'UPDATE' then split_part(split_part(query_text_cleaned, '\n', 1), ' ', 2)
            when query_type = 'DELETE' then split_part(split_part(query_text_cleaned, '\n', 1), ' ', 3)
        end as object_reference,
        split_part(object_reference, '.', 1) as database_extracted,
        split_part(object_reference, '.', 2) as schema_extracted,
        split_part(object_reference, '.', 3) as table_extracted,
    from query_text_cleaned
        left join snowflake_users
            on query_text_cleaned.user_name = snowflake_users.user_name
        left join deel_org_chart
            on deel_org_chart.deel_work_email = snowflake_users.user_email

    where
        start_time::date = current_date - 1
        and upper(query_text_cleaned.user_name) not in ('ADAPTIVE_MONITOR')
        and role_name not in ('USERADMIN')
        and query_type in ('DROP', 'UPDATE', 'DELETE')
        and query_type_enriched in ('DROP VIEW', 'DROP SCHEMA', 'DROP TABLE', 'DROP DATABASE', 'UPDATE', 'DELETE')
        and upper(database_extracted) in (
            'ANALYTICS',
            'TRANSFORMATION',
            'RAW',
            'OUTBOUND_INTEGRATIONS',
            'PEOPLE_ANALYTICS',
            'PEOPLE_ANALYTICS_RAW'
        )
),

table_output as (
    /* aggregate for table output */
    select
        user_name,
        coalesce(slack_user_id, 'S07T0112Q5U') as slack_user_id,
        upper(database_extracted) as database_extracted,
        query_type_enriched,
        count(*) as query_count
    from queries_parsed
    group by all
)

select *
from table_output
order by 1, 2, 3, 4

-- -- in the case that you need to drill into a detailed view...
-- -- commend out the above query and use the query below
-- -- you can alter the date filter on line 36 as needed

-- select
--     query_id,
--     user_name,
--     role_name,
--     execution_status,
--     query_text,
--     query_type_enriched,
--     object_reference,
-- from queries_parsed
-- order by 1, 2, 3, 4
