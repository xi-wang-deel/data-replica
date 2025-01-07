-- dim_jira_issue_countries.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['jira']
) }}

with multiselect_history as (
    select *
    from {{ ref('stg_jira_deel__issue_multiselect_history') }}
),

field_option as (
    select *
    from {{ ref('stg_jira_deel__field_option') }}
),

issues as (
    select
        issue_id,
        issue_key
    from {{ ref('base_jira_deel__issues') }}
),

country as (
    select
        alpha_2,
        common_name,
        webflow_name
    from {{ ref('int_country') }}
),

final as (
    select

        -- PK
        {{ dbt_utils.generate_surrogate_key(['ims.issue_id', 'ims.field_id', 'fo.field_option_name']) }} as pk,


        -- IDs
        ims.issue_id,

        -- Strings
        i.issue_key,
        iff(
            ims.field_id = 'customfield_10919', 'All Countries - Multiselect - 1',
            'All Countries - Multiselect - 2'
        ) as all_countries_category,
        iff(fo.field_option_name::string = 'United States', 'The United States of America', fo.field_option_name::string) as country,
        c.alpha_2 as country_code_alpha_2


        -- Numerics


        -- Booleans


        -- Dates

        -- Timestamps


        -- Semi-structured data


    from
        multiselect_history as ims
        left join field_option as fo
            on ims.value::string = fo.id::string
        left join issues as i
            on ims.issue_id = i.issue_id
        left join country as c
            on country = c.webflow_name
    where
        ims.field_id in ('customfield_10919', 'customfield_10920')
        and ims.is_active = true
        and ims.value is not null
)

select *
from
    final
