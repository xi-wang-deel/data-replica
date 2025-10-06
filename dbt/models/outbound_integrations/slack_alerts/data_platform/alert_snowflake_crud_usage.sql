-- alert_snowflake_crud_usage.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts', 'security_monitoring'],
) }}

with qtc as (
    /* remove text from query text object to more easily parse */
    select
        *,
        trim(replace(replace(replace(regexp_replace(replace(lower(query_text), 'if exists ', ''), '["()]', ''), 'identifier', ''), ';', ''), ''''))
            as query_text_cleaned
    from {{ ref('stg_security_monitoring__admin_account_usage_query_history_archive') }}
),

snowflake_users as (
    select
        name as user_name,
        lower(email) as user_email
    from {{ ref('stg_snowflake_security_monitoring__users_active') }}
),

deel_org_chart as (
    select
        lower(deel_work_email) as deel_work_email,
        slack_user_id
    from {{ ref('dim_deel_org_chart_relationships') }}
),

queries_parsed as (
    /* utilize case statements to parse and enrich query type and object references in the CRUD statement.
       parse the object reference to assign database, schema, and table */
    select
        qtc.query_id,
        snowflake_users.user_name,
        snowflake_users.user_email,
        deel_org_chart.slack_user_id,
        qtc.database_name,
        qtc.schema_name,
        qtc.role_name,
        qtc.execution_status,
        qtc.query_text,
        qtc.query_text_cleaned,
        case
            when qtc.query_type = 'DROP'
                then upper(split_part(qtc.query_text_cleaned, ' ', 1)) || ' ' || upper(split_part(qtc.query_text_cleaned, ' ', 2))
            else qtc.query_type
        end as query_type_enriched,
        case
            when qtc.query_type = 'DROP' then split_part(qtc.query_text_cleaned, ' ', 3)
            when qtc.query_type = 'UPDATE' then split_part(split_part(qtc.query_text_cleaned, '\n', 1), ' ', 2)
            when qtc.query_type = 'DELETE' then split_part(split_part(qtc.query_text_cleaned, '\n', 1), ' ', 3)
        end as object_reference,
        split_part(object_reference, '.', 1) as database_extracted,
        split_part(object_reference, '.', 2) as schema_extracted,
        split_part(object_reference, '.', 3) as table_extracted
    from qtc
        left join snowflake_users
            on qtc.user_name = snowflake_users.user_name
        left join deel_org_chart
            on snowflake_users.user_email = deel_org_chart.deel_work_email

    where
        qtc.start_time::date = current_date - 1
        and upper(qtc.user_name) not in ('ADAPTIVE_MONITOR')
        and qtc.role_name not in ('USERADMIN')
        and qtc.query_type in ('DROP', 'UPDATE', 'DELETE')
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
