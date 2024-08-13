-- peo_contracts.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_peo',
    unique_key = 'deel_contract_id',
    tags = ['hourly'],
  )
}}

with final as (
    select

        contracts.*,

        -- Organization Applications
        org_app.peo_organization_application_id,
        {{ dbt_utils.star(from=ref('stg_deel_peo__peo_organization_applications'),
                          except=['peo_organization_application_id', 'organization_id', 'legal_entity_public_id'],
                                  relation_alias = 'org_app', prefix = 'ORGANIZATION_APPLICATION_') }},

        -- Terminations
        t.peo_employee_termination_id,
        t.termination_impact_id,
        c.termination_end_date,
        c.is_termination_executed,
        {{ dbt_utils.star(from=ref('stg_deel_peo__peo_employee_terminations'),
                          except=['peo_employee_termination_id', 'peo_contract_id', 'public_id', 'termination_impact_id'],
                                  relation_alias = 't', prefix = 'TERMINATION_') }},
        -- Prospects
        pp.peo_prospect_id,
        {{ dbt_utils.star(from=ref('int_peo_prospects'),
                  except=['peo_prospect_id', 'services_selected_at', 'ghq_started_at', 'ghq_submitted_at',
                          'risk_underwriting_started_at', 'risk_under_writing_submitted_at'],
                          relation_alias = 'pp', prefix = 'PROSPECTS_') }}

    from {{ ref('int_peo_contracts') }} as contracts
        left join {{ ref('stg_deel_peo__peo_organization_applications') }} as org_app
            on contracts.organization_id = org_app.organization_id
        left join {{ ref('stg_deel_peo__peo_employee_terminations') }} as t
            on contracts.peo_contract_id = t.peo_contract_id
        left join {{ ref('int_peo_prospects') }} as pp
            on pp.organization_id = contracts.organization_id
        left join {{ ref('int_contracts') }} as c
            on contracts.deel_contract_id = c.contract_id
)

select *
from final
