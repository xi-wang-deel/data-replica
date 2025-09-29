-- alert_eor_mass_terminations.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with all_hrx_country_owners as (

    select
        hrx.contract_country,
        array_agg(distinct hrx.admin_profile_full_name) as all_hrx_country_owners,
        array_agg(distinct hrx_deel.slack_user_id) as all_hrx_slack_user_ids
    from {{ ref('dim_admin_profile_eor_contracts') }} as hrx
        left join {{ ref('int_deel_employees') }} as hrx_deel
            on hrx.admin_profile_email = hrx_deel.deel_work_email
    group by 1

),

all_legal_country_owners as (

    select
        country_code,
        array_agg(distinct assigned_full_name) as all_legal_country_owners,
        array_agg(distinct assigned_slack_user_id) as all_legal_country_owner_slack_user_ids
    from {{ ref('dim_country_assignments') }}
    where assigned_role = 'Country Owner'
    group by 1

),

final as (
    select
        c.organization_id,
        c.company_name,
        count(distinct c.contract_id) as active_terminations,
        listagg(distinct c.employment_country, ', ') as countries_impacted,
        max(c.termination_created_at) as most_recent_termination_requested_at,
        array_to_string(array_distinct(array_flatten(array_agg(distinct hrx.all_hrx_country_owners))), ', ') as hrx_owners,
        array_to_string(array_distinct(array_flatten(array_agg(distinct lco.all_legal_country_owners))), ', ') as legal_country_owners,
        listagg(distinct csm.csm) as csm_owners,
        array_distinct(
            array_flatten([
                array_flatten(array_agg(distinct hrx.all_hrx_slack_user_ids)),
                array_flatten(array_agg(distinct lco.all_legal_country_owner_slack_user_ids)),
                array_agg(distinct csm_deel.slack_user_id)
            ])
        )
            as slack_user_ids
    from {{ ref('dim_eor_contracts') }} as c
        left join all_hrx_country_owners as hrx
            on c.contract_country = hrx.contract_country
        left join all_legal_country_owners as lco
            on c.contract_country = lco.country_code
        left join {{ ref('dim_organization') }} as csm
            on c.organization_id = csm.organization_id
        left join {{ ref('int_deel_employees') }} as csm_deel
            on csm.csm_email = csm_deel.deel_work_email
    where
        c.has_termination_details = true
        and c.is_termination_executed = false
        and c.organization_id != 3536
        and c.termination_type = 'TERMINATION'
    group by all
    having
        active_terminations >= 3
        and most_recent_termination_requested_at >= current_date - 7
)

select *
from final
limit 5
