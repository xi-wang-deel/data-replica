--alert_no_compliance_issue_for_country_ever.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with
country_mapping as ( -- remaps some country names that have accents or different names
    select
        alpha_2,
        case
            when webflow_name = 'Czechia' then 'Czech Republic'
            when webflow_name = 'Côte d''Ivoire' then 'Cote d''Ivoire'
            when webflow_name = 'The United States of America' then 'United States'
            when webflow_name = 'Cabo Verde' then 'Cape Verde'
            when webflow_name = 'Curaçao' then 'Curacao'
            when webflow_name = 'Réunion' then 'Reunion'
            else webflow_name
        end as country_name
    from {{ ref('dim_country') }}
),

slack_user_groups as ( -- get the slack group information for country team slack groups abd extract and format the country name
    select
        user_group_id,
        lower(split(user_group_name, ' Country Team')[0]) as country,
        replace(country, ' ') as country_formatted
    from {{ ref('stg_slack_deel__user_groups') }}
    where user_group_handle ilike '%-country-team'
),

contracts_per_country as ( -- get the number of active contracts per contract type for each country
    select
        contract_country,
        count_if(contract_type_main = 'eor') as active_eor_contracts,
        count_if(contract_type_main = 'gp') as active_gp_contracts,
        count_if(contract_type_main = 'ic') as active_ic_contracts,
        count_if(contract_type_main in ('eor', 'gp', 'ic')) as active_eor_gp_ic_contracts
    from {{ ref('dim_contracts') }}
    where is_active_now = true
    group by 1
),

compliance_issues_per_country as ( -- get the last compliance issue for each country
    select
        country.country_name as country,
        country.alpha_2 as country_code,
        s.user_group_id,
        max(issues.created_at) as last_compliance_issue_created_at,
        datediff(day, last_compliance_issue_created_at, current_date) as days_since_last_compliance_issue
    from
        country_mapping as country
        left join {{ ref('fact_jira_issues') }} as issues
            on
                lower(replace(country.country_name, ' ')) = lower(replace(issues.all_countries, ' '))
                and project_key = 'COMPSD'
                and issue_type = 'Continuous Compliance - Parent'
                and status_name != 'Rejected'
        left join slack_user_groups as s
            on lower(replace(country.country_name, ' ')) = s.country_formatted
    group by 1, 2, 3
),

final as ( -- filter for countries where there has never been a compliance issue, but there are active contracts
    select
        comp.country,
        'Compliance issue never received' as message,
        comp.user_group_id,
        contracts.active_eor_contracts,
        contracts.active_gp_contracts,
        contracts.active_ic_contracts
    from compliance_issues_per_country as comp
        inner join contracts_per_country as contracts
            on comp.country_code = contracts.contract_country
    where
        comp.days_since_last_compliance_issue is null
        and contracts.active_eor_gp_ic_contracts > 0
        and comp.user_group_id is not null
    order by country
)

select *
from final
