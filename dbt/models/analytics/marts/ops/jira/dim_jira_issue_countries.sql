-- dim_jira_issue_countries.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['jira']
) }}

{% set country_standarized = [
    ["'Macau'", "'Macao'"],
    ["'U.S. Virgin Islands'", "'Virgin Islands, U.S.'"],
    ["'Palestinian Territories'", "'Palestine'"],
    ["'Gaza Strip'", "'Palestine'"],
    ["'Czech Republic'", "'Czechia'"],
    ["'United States'", "'The United States of America'"],
    ["'British Virgin Islands'", "'Virgin Islands, British'"],
    ["'Syria'", "'Syrian Arab Republic'"],
    ["'North Korea'", "'Korea, Democratic People''s Republic of'"],
    ["'Myanmar [Burma]'", "'Myanmar'"],
    ["'Viet Nam'", "'Vietnam'"],
    ["'Netherlands Antilles'", "'Sint Maarten (Dutch part)'"],
    ["'Macedonia [FYROM]'", "'North Macedonia'"],
    ["'Brunei'", "'Brunei Darussalam'"],
    ["'Cape Verde'", "'Cabo Verde'"],
    ["'Congo [Republic]'", "'Congo'"],
] %} --list of countries name to replace to be able to join to int_country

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
    from {{ ref('stg_seeds_countries') }}
),

final as (
    select

        -- PK
        {{ dbt_utils.generate_surrogate_key(['ims.issue_id', 'ims.field_id', 'fo.field_option_name']) }} as pk,


        -- IDs
        ims.issue_id,

        -- Strings
        i.issue_key,
        case
            when ims.field_id = 'customfield_10919' then 'All Countries - Multiselect - 1'
            when ims.field_id = 'customfield_10920' then 'All Countries - Multiselect - 2'
            when ims.field_id = 'customfield_15060' then 'All Countries - Multiselect - 3'
        end as all_countries_category,
        --Replaces a Country Name with the standarized Country Name from the set
        case
            {% for row in country_standarized %}
                when fo.field_option_name::string = {{ row[0] }} then {{ row[1] }}
            {% endfor %}
            else fo.field_option_name::string
        end as country,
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
        ims.field_id in ('customfield_10919', 'customfield_10920', 'customfield_15060')
        and ims.is_active = true
        and ims.value is not null
)

select *
from
    final
