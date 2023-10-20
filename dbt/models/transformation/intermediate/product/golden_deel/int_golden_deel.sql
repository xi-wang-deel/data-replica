-- int_golden_deel.sql

{{ config(
    materialized = 'table',
    schema = 'product',
    unique_key = 'organization_id',
    tags = ['daily', 'product'],
    persist_docs = {'relation': true, 'columns': true}
) }}

with active_contracts as (
    select
        contract.contract_id,
        contract.contract_oid,
        contract.hris_profile_id,
        contract.contract_type_main,
        contract.contract_type_group,
        b_team.organization_id
    from {{ ref('stg_deel_public__contract') }} as contract
        left join {{ ref('int_all_contracts_activation_dates') }} as activation_dates
            on contract.contract_oid = activation_dates.contract_oid
        left join {{ ref('base_team') }} as b_team
            on contract.team_id = b_team.team_id
    where activation_dates.is_active_now = true
),

all_organizations as (
    select
        bo.organization_id,
        bo.legal_company_name_clean,
        bo.organization_admin_emails,
        sfaa.company_size_segment,
        sfaa.company_segment,
        sfaa.account_csm_segment,
        sfaa.industry

    from {{ ref('base_organization') }} as bo
        left join {{ ref('stg_deel_public__salesforce_accounts') }} as sfa
            on bo.organization_id = sfa.organization_id
        left join {{ ref('active_salesforce_accounts') }} as sfaa
            on sfa.sf_account_id = sfaa.account_id
),

-----------------------------------------
-- features per org level
-----------------------------------------
workflows_per_org as (
    select
        organization_id,
        count(distinct hris_workflow_id) as total_active_workflows
    from {{ ref('stg_deel_public__hris_workflows') }}
    where is_active = true
    group by 1
),

-- feature_per_org2 as (
--     select null
-- ),
--
-- feature_per_org3 as (
--     select null
-- ),

-----------------------------------------
-- features per contract level
-----------------------------------------

equipments_per_contract as (
    select
        any_equipment_contract_id as contract_id,
        count(distinct any_equipment_id) as number_of_equipments

    from {{ ref('int_equipment_activity') }}
    where date = current_date()
    group by 1
),

autopay_per_contract as (
    select
        child_invoices.contract_id,
        count(case when parent_invoices.autopay_rule_id in (6, 7) then 1 end) -- Payments from teams with autopay turned ON. If users have Autopayments enabled, payments will be automatically processed for invoices as they become pending payment.
        / nullif(count(distinct child_invoices.invoice_id), 0) as autopay_invoice_rate
    from
        {{ ref('base_invoices') }} as parent_invoices
        inner join {{ ref('base_invoices') }} as child_invoices
            on parent_invoices.invoice_id = child_invoices.parent_invoice_id and child_invoices.contract_id > 0
    where
        parent_invoices.is_parent_invoice = true
        and parent_invoices.is_paid = true
        and date_trunc('month', parent_invoices.paid_at) = date_trunc('month', current_date())
    group by 1
),

-- feature_per_contract2 as (
--     select null
-- ),
--
-- feature_per_contract3 as (
--     select null
-- ),


-----------------------------------------
-- aggregates
-----------------------------------------

final as (
    select
    -- main info
        ao.organization_id,
        ao.legal_company_name_clean,
        ao.organization_admin_emails,
        ao.company_size_segment,
        ao.company_segment,
        ao.account_csm_segment,
        ao.industry,

        -- active contracts per type
        count(case when ac.contract_type_main = 'ic' then 1 end) as active_ic_contracts,
        count(case when ac.contract_type_main = 'gp' then 1 end) as active_gp_contracts,
        count(case when ac.contract_type_main = 'hris' then 1 end) as active_hris_contracts,
        count(case when ac.contract_type_main = 'eor' then 1 end) as active_eor_contracts,
        count(case when ac.contract_type_main = 'peo' then 1 end) as active_peo_contracts,

        -- org level features
        -- workflows
        max(coalesce(wpo.total_active_workflows, 0)) as total_active_workflows_per_org,
        --         case
        --             when total_active_workflows_per_org = 0 then 'no_adoption'
        --             when total_active_workflows_per_org > 0 and total_active_workflows_per_org < 4 then 'ok'
        --             when total_active_workflows_per_org >= 4 then 'good'
        --         end as workflows_usage_level,


        -- contract level features
        -- IC: equipment
        count(case when ac.contract_type_main = 'ic' and epc.contract_id is not null then 1 end) as active_ic_contracts_with_equipment,
        coalesce(active_ic_contracts_with_equipment / nullif(active_ic_contracts, 0), 0) as pct_active_ic_contracts_with_equipment,
        --         case
        --             when pct_active_ic_contracts_with_equipment = 0 then 'no_adoption'
        --             when pct_active_ic_contracts_with_equipment < 0.02 then 'ok'
        --             when pct_active_ic_contracts_with_equipment >= 0.02 then 'good'
        --         end ic_equipment_usage_level,

        -- IC: autopay
        count(case when ac.contract_type_main = 'ic' and apc.autopay_invoice_rate > 0 then 1 end) as active_ic_contracts_with_autopay,
        coalesce(active_ic_contracts_with_autopay / nullif(active_ic_contracts, 0), 0) as pct_active_ic_contracts_with_autopay

    from all_organizations as ao
        left join active_contracts as ac
            on ao.organization_id = ac.organization_id
        left join workflows_per_org as wpo
            on ao.organization_id = wpo.organization_id
        left join equipments_per_contract as epc
            on ac.contract_id = epc.contract_id
        left join autopay_per_contract as apc
            on ac.contract_id = apc.contract_id
    group by 1, 2, 3, 4, 5, 6, 7
)

select * from final
