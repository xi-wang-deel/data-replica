-- churn_and_retention

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
  )
}}

with churn_and_retention as (
    select *
    from {{ ref('fact_churn_and_retention') }}
),

vitally_notes as (
    select *
    from {{ ref('vitally_notes_api') }}
),

vitally_escalation_activity as (
    select
        organization_id,
        date_trunc(month, note_created_at) as analysed_month
    from vitally_notes
    where note_category_id = '80a4cb1d-a770-4cc1-935f-65cd7e8143a7'
    group by 1, 2
),

vitally_saas_note_activity as (
    select
        organization_id,
        date_trunc(month, note_created_at) as analysed_month,
        listagg(note_saas_drop_reason, '; ') as note_saas_drop_reason,
        listagg(note_saas_drop_reason_detail, '; ') as note_saas_drop_reason_detail
    from vitally_notes
    where note_category_id = '4394d048-a00b-4fef-a8be-a221f202f40e'
    group by 1, 2
),

eor_terminations as (
    select
        c.contract_id,
        case
            when et.type = 'RESIGNATION' then 'eor resignation'
            when et.type = 'TERMINATION' then 'eor termination'
        end as eor_termination_type
    from
        {{ ref('fact_contracts') }} as c
        inner join {{ ref('fact_eor_contracts') }} as ec
            on c.contract_id = ec.contract_id
        inner join {{ ref('eor_termination_flows') }} as et
            on
                ec.eor_contract_id = et.eor_contract_id
                and et.status = 'COMPLETED'
                and et.cancelled_at is null
),

final as (
    select
        c.unique_key,
        c.analysed_month,
        c.contract_id,
        c.contract_oid,
        c.contract_activity_type,
        c.is_contract_churn_final,
        c.organization_activity_type,
        c.is_org_churn_final,
        c.contract_type,
        c.contract_type_group,
        c.contract_country,
        c.is_contract_free,
        c.is_discount_end,
        c.contract_first_month,
        c.is_contract_first_month,
        c.contract_completed_at,
        c.is_contract_completed_month,
        c.is_contract_completed,
        c.contract_status,
        lower(iff(c.is_contract_completed = true, coalesce(et.eor_termination_type, c.contract_end_type), null)) as contract_end_type,
        c.contract_end_reason,
        c.is_contract_saved,
        c.was_migrated_to_gp,
        c.has_work_visa_contract,
        c.has_benefits,
        c.has_shield,
        c.has_hofy,
        c.has_we_work,
        c.has_nda,
        c.has_background_check,
        c.has_contract_add_on,
        c.organization_id,
        c.is_org_integrated,
        c.is_org_jira_client_escalated,
        vea.organization_id is not null as is_org_vitally_churn_noted,
        vsdn.organization_id is not null as is_org_vitally_saas_drop_noted,
        c.is_org_wework,
        c.is_org_hofy,
        c.is_org_provided,
        c.is_org_nda,
        c.is_org_dpa,
        c.is_org_shield,
        c.org_integration_types,
        c.has_onboarding_assignment,
        c.org_first_month,
        c.is_org_first_month,
        c.prev_org_churn_month,
        c.churned_reason,
        c.churned_sub_reason,
        c.churned_addressable,
        vsdn.note_saas_drop_reason,
        vsdn.note_saas_drop_reason_detail,
        c.revenue_stream,
        c.local_currency,
        c.contracts_expected,
        c.contracts_new,
        c.contracts_upsell,
        c.contracts_price_up,
        c.contracts_flat,
        c.contracts_price_down,
        c.contracts_at_risk,
        c.contracts_no_payment,
        c.contracts_realized,
        c.contracts_retained,
        c.mrr_expected,
        c.mrr_new,
        c.mrr_upsell,
        c.mrr_price_up,
        c.mrr_flat,
        c.mrr_price_down,
        c.mrr_at_risk,
        c.mrr_no_payment,
        c.mrr_retained,
        c.mrr_realized,
        c.mrr_diff,
        c.orgs_expected,
        c.orgs_new,
        c.orgs_growth,
        c.orgs_flat,
        c.orgs_contraction,
        c.orgs_at_risk,
        c.orgs_return,
        c.orgs_churned,
        c.orgs_retained,
        c.orgs_active
    from
        churn_and_retention as c
        left join eor_terminations as et
            on c.contract_id = et.contract_id
        left join vitally_escalation_activity as vea
            on
                c.organization_id = vea.organization_id
                and c.analysed_month = vea.analysed_month
        left join vitally_saas_note_activity as vsdn
            on
                c.organization_id = vsdn.organization_id
                and c.analysed_month = vsdn.analysed_month
                and c.organization_activity_type in ('churn', 'contraction', 'at risk') -- due to data issues, only bring in note data when org activity has a negative change
)

select *
from final
