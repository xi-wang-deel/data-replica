-- int_onboarding_contract_attribution_payroll.sql

{{
  config(
    materialized = 'table',
    schema = 'onboarding',
    tags = ['bi_daily']
  )
}}

with

payroll_success_plans as (
    select
        *,
        -- For payroll success plans:
        -- * The attribution window doesn't have a beginning
        -- * The attribution window ends 6 months after the 1st day of the month of the Actual Go-Live Date 
        -- (default to Current Expected Go-Live Date / OF Expected Go-Live Date) or Closed Date - whichever is greater
        dateadd(
            month,
            6,
            date_trunc(
                month,
                greatest(
                    coalesce(
                        payroll_kickoff_date,
                        current_expected_go_live_date,
                        of_expected_go_live_date
                    ),
                    coalesce(
                        closed_date,
                        '1900-01-01'
                    )
                )
            )
        ) as attribution_window_end

    from {{ ref('int_gainsight_success_plan_by_product') }}

    where primary_product_code in ('gp', 'peo', 'usp')
),

payroll_revenues as (
    select
        frb.contract_id,
        min(ici.issued_at)::date as first_saas_revenue_invoice_issued_date,
        date_trunc('month', min(ici.issued_at))::date as first_contract_cycle_date

    from
        {{ ref('fact_revenues_base') }} as frb
        left join {{ ref('int_child_invoices') }} as ici
            on frb.invoice_id = ici.invoice_id
    where
        frb.contract_id is not null
        and frb.new_revenue_type = 'SaaS Subscription'
        and frb.primary_product_code in ('gp', 'peo', 'usp')

    group by all
),

payroll_contracts_enhanced as (
    select
        ic.contract_id,
        ic.organization_id,
        ic.client_legal_entity_id,
        ic.hris_profile_id,
        -- PEO MSA contracts are stored under the 'no_primary_product_attributed' product so they will be excluded
        -- USP MSA contracts are stored under the 'gp' product, so they will be associated with GP instead of USP
        -- Logic to be reviewed in int_contracts at a later stage
        ic.primary_product_code,
        -- GP / USP:
        -- * contract_type = 'global_payroll' represents a worker contract
        -- * contract_type = 'gp_client_agreement' represents an MSA contract
        -- PEO:
        -- * contract_type = 'peo' represents a worker contract
        -- * contract_type = 'peo_csa' represents an MSA contract
        ic.contract_type,
        ic.contract_country as country,
        ic.status,

        -- For payroll contracts, the most relevant date is the First Contract Cycle Date
        -- (fallback to First Revenue Date / Activated Date / Created Date)
        coalesce(
            pr.first_contract_cycle_date,
            ic.first_revenue_date::date,
            ic.activated_at::date,
            ic.created_at::date
        ) as contract_attribution_date

    from
        {{ ref('int_contracts') }} as ic
        left join payroll_revenues as pr
            on ic.contract_id = pr.contract_id

    where 
        (
            ic.primary_product_code in ('gp', 'peo', 'usp')
            or ic.contract_type = 'peo_csa'
        )
),

payroll_contracts_attributed as (
    select
        ce.organization_id,
        coalesce(ce.client_legal_entity_id, psp.entity_id) as legal_entity_id,
        ce.hris_profile_id,
        ce.contract_id,
        ce.primary_product_code,
        ce.contract_type,
        ce.contract_attribution_date,
        psp.sf_opportunity_id as attributed_opportunity_id,
        'high' as attribution_strength,
        true as is_strong_attribution,
        psp.success_plan_id as attributed_success_plan_id

    from
        payroll_contracts_enhanced as ce
        left join payroll_success_plans as psp
            on
                ce.organization_id = psp.organization_id
                and ce.primary_product_code = psp.primary_product_code
                and (
                    ce.client_legal_entity_id = psp.entity_id
                    or ce.country = psp.country_code
                    or ce.country = psp.location_code
                )
                and ce.contract_attribution_date <= psp.attribution_window_end

    -- In case the contract can be associated with multiple success plans, we take the latest one
    qualify row_number() over (partition by ce.contract_id order by psp.success_plan_id desc) = 1
),

final as (
    select
        -- IDs --
        organization_id,
        legal_entity_id,
        contract_id,
        attributed_opportunity_id,
        attributed_success_plan_id,

        -- Strings --
        primary_product_code,
        contract_type,
        attribution_strength,

        -- Booleans --
        is_strong_attribution,

        -- Dates / Timestamps --
        contract_attribution_date

    from payroll_contracts_attributed
)

select *

from final