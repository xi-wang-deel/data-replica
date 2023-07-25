-- rpt_vitally_projects_global_payroll.sql

{{
  config(
    materialized = 'table',
    schema = 'success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['hourly']
  )
}}

with projects as (
    select
        *,
        {{ dbt_utils.surrogate_key(['organization_id', 'country_code']) }} as org_country_key
    from {{ ref('int_vitally_projects') }}
    where project_category_id = 'cbdddb48-6774-438f-b6a6-a3256d815e0d'
),

gp_msa_data as ( -- Todo: this is temporary to set up the structure - need to review with stakeholders around msa and invoice logic
    select
        organization_id,
        country,
        initial_effective_date as msa_sign_date,
        cast(first_payment_at as date) as generated_invoice_date, -- use cast to avoid issue with surrogate key CAST
        {{ dbt_utils.surrogate_key(['organization_id', 'country']) }} as org_country_key
    from {{ ref('fact_contracts') }}
    where
        contract_type in ('gp_client_agreement')
    qualify row_number() over (partition by organization_id, country order by initial_effective_date asc) = 1
),

final as (
    select
        p.project_id,
        p.organization_id,
        p.owner_id,
        p.project_category_id,
        p.project_status_id,
        p.vitally_link,

        -- Strings
        p.owner_email,
        p.project_name,
        p.project_status,
        p.project_category,
        p.country_name,
        p.country_code,

        -- Numerics
        p.employees_onboarded,
        datediff(day, gp_msa.msa_sign_date, p.actual_go_live_date) as days_to_onboard_agl,
        datediff(day, gp_msa.msa_sign_date, gp_msa.generated_invoice_date) as days_to_onboard_gi,
        datediff(month, p.planned_go_live_date, current_date) as months_since_pgl,

        -- Booleans
        p.is_project_planned,
        p.is_project_go_live,
        p.is_project_go_live_by_pgl,
        p.actual_go_live_date <= gp_msa.generated_invoice_date as is_project_go_live_by_gi,
        p.is_project_abandoned,
        p.is_project_active,

        -- Dates
        p.planned_go_live_date,
        p.actual_go_live_date,
        gp_msa.msa_sign_date,
        gp_msa.generated_invoice_date,

        -- Timestamps
        p.created_at
    from
        projects as p
        left join gp_msa_data as gp_msa
            on p.org_country_key = gp_msa.org_country_key
)

select *
from final
