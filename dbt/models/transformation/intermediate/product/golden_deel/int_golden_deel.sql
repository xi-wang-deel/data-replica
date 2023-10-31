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

documents_engagement as (
    -- submissions
    select
        profile_id,
        datediff(day, updated_at, current_date()) as days_since_last_engagement
    from {{ ref('stg_deel_public__worker_document_submissions') }}

    union all
    -- signatures
    select
        profile_id,
        datediff(day, sign_date_time, current_date()) as days_since_last_engagement
    from {{ ref('stg_deel_public__worker_document_signatures') }}

    union all
    -- acknowledgements
    select
        profile_id,
        datediff(day, acknowledgement_date_time, current_date()) as days_since_last_engagement
    from {{ ref('stg_deel_public__worker_document_acknowledgements') }}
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

org_chart_and_deel_hr_per_org as (
    select
        organization_id,
        org_chart_threshold_reached_date is not null as is_org_chart_adopted,
        setup_date is not null as is_deel_hr_adopted
    from {{ ref('deel_hr_activation') }}
),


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

documents_engagement_per_contract as (
    select
        coalesce(ec.contract_id, c.contract_id) as contract_id,
        count(distinct coalesce(ec.contract_id, c.contract_id)) as count_of_docs_engagements
    from {{ ref('stg_deel_public__profile') }} as p
        left join {{ ref('stg_deel_public__contract') }} as c
            on p.profile_id = c.contractor_profile_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on c.contract_id = ec.employee_contract_id and c.contract_type = 'employee'
        inner join documents_engagement as de
            on p.profile_id = de.profile_id and de.days_since_last_engagement <= 90
    group by 1
),


-----------------------------------------
-- aggregates
-----------------------------------------

aggregates as (
    select
    -- MAIN INFO
        ao.organization_id,
        ao.legal_company_name_clean,
        ao.organization_admin_emails,
        ao.company_size_segment,
        ao.company_segment,
        ao.account_csm_segment,
        ao.industry,

        -- ACTIVE CONTRACTS PER TYPE
        count(case when ac.contract_type_main = 'ic' then ac.contract_id end) as active_ic_contracts,
        count(case when ac.contract_type_main = 'gp' then ac.contract_id end) as active_gp_contracts,
        count(case when ac.contract_type_main = 'hris' then ac.contract_id end) as active_hris_contracts,
        count(case when ac.contract_type_main = 'eor' then ac.contract_id end) as active_eor_contracts,
        count(case when ac.contract_type_main = 'peo' then ac.contract_id end) as active_peo_contracts,
        count(ac.contract_id) as total_active_contracts,


        -- ORG LEVEL FEATURES
        -- workflows
        max(coalesce(wpo.total_active_workflows, 0)) as total_active_workflows_per_org,

        -- org_chart
        max(ocdh.is_org_chart_adopted) as is_org_chart_adopted,

        -- deel_hr
        max(ocdh.is_deel_hr_adopted) as is_deel_hr_adopted,


        -- CONTRACT LEVEL FEATURES
        -- equipment - all contract types
        count(case when epc.contract_id is not null then ac.contract_id end) as active_contracts_with_equipment,
        coalesce(active_contracts_with_equipment / nullif(total_active_contracts, 0), 0) as pct_active_contracts_with_equipment,

        -- autopay - all contract types
        count(case when apc.autopay_invoice_rate > 0 then ac.contract_id end) as active_contracts_with_autopay,
        coalesce(active_contracts_with_autopay / nullif(total_active_contracts, 0), 0) as pct_active_contracts_with_autopay,

        -- documents - all contract types
        count(case when dpc.count_of_docs_engagements > 0 then ac.contract_id end) as active_contracts_with_documents,
        coalesce(active_contracts_with_documents / nullif(total_active_contracts, 0), 0) as pct_active_contracts_with_documents

    from all_organizations as ao
        left join active_contracts as ac
            on ao.organization_id = ac.organization_id
        left join workflows_per_org as wpo
            on ao.organization_id = wpo.organization_id
        left join org_chart_and_deel_hr_per_org as ocdh
            on ao.organization_id = ocdh.organization_id

        left join equipments_per_contract as epc
            on ac.contract_id = epc.contract_id
        left join autopay_per_contract as apc
            on ac.contract_id = apc.contract_id
        left join documents_engagement_per_contract as dpc
            on ac.contract_id = dpc.contract_id

    group by 1, 2, 3, 4, 5, 6, 7
),

final as (

    select
    -- IDs
        organization_id,

        -- Strings
        legal_company_name_clean,
        organization_admin_emails,
        company_size_segment,
        company_segment,
        account_csm_segment,
        industry,

        -- Numerics
        active_ic_contracts,
        active_gp_contracts,
        active_hris_contracts,
        active_eor_contracts,
        active_peo_contracts,
        total_active_contracts,

        total_active_workflows_per_org,
        active_contracts_with_equipment,
        active_contracts_with_autopay,
        active_contracts_with_documents,

        pct_active_contracts_with_equipment,
        pct_active_contracts_with_autopay,
        pct_active_contracts_with_documents,


        -- Booleans
        is_org_chart_adopted,
        is_deel_hr_adopted

    from aggregates

)

select *
from final
