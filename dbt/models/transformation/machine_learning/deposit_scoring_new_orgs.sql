{{ config(
    materialized = 'table',
    schema = 'machine_learning',
    tags = ['weekly']
) }}

with organizations as (
    select
        organization_id,
        name,
        created_date::date as created_date,
        date_trunc('week', created_date)::date as week,
        first_payment_date_including_deposits::date as first_payment_date_including_deposits,
        datediff(day, created_date, first_payment_date_including_deposits) as days_after_first_payment_including_deposits,
        first_deposit_date::date as first_deposit_date,
        datediff(day, created_date, first_deposit_date) as days_after_deposit,
        first_payment_date::date as first_payment_date,
        datediff(day, created_date, first_payment_date) as days_after_first_payment,
        deel_hr_enabled,
        is_fake_org,
        coalesce(domain is null, false) as is_domain_missing,
        has_early_invoice_processing,
        datediff(day, created_date, msa_client_first_signature_timestamp) as days_after_msa_signature,
        coalesce(billing_country_code is null or billing_country_code != 'Unknown', false)
            as is_billing_country_missing,
        coalesce(legal_entity_country_code is null or legal_entity_country_code != 'Unknown', false)
            as is_legal_entity_country_missing,
        source,
        source ilike 'inbound%' as is_source_inbound,
        source ilike 'outbound%' as is_source_outbound,
        company_size_segment,
        company_segment,
        account_csm_segment,
        industry,
        marketing_channel_first,
        marketing_channel_last,
        marketing_channel_first = marketing_channel_last as is_first_last_marketing_channel_same
    from
        {{ ref('dim_organization') }}
),

onboarding_details as (
    select
        organization_id,
        days_in_onboarding,
        is_signed_up_to_deel,
        has_company_details_provided,
        is_first_contract_created,
        is_payment_method_setup,
        has_all_onboarding_steps_completed
    from
        {{ ref('dim_organization_onboarding_info') }}
),

cnt_entities as (
    select
        organization_id,
         sum(case when legal_type = 'company' then 1 else 0 end) as count_company_entities,
         sum(case when legal_type = 'individual' then 1 else 0 end) as count_individual_entities
    from
        {{ ref('dim_legal_entity') }}
    group by 
        organization_id
), 

entity_details as (
    select
        organization_id,
        coalesce(registration_number is null, false) as registration_number_missing,
        coalesce(vat_id is null, false) as vat_id_missing,
        coalesce(phone_number is null, false) as phone_number_missing
    from 
        {{ ref('dim_legal_entity') }}
    where 
        sequence_number_of_entity_per_org = 1
),
        
first_contracts as (
    select 
        organization_id,
        min(created_at) as first_contract_at
    from 
        {{ ref('fact_contracts') }}
    where 
        contract_type_group = 'eor'
    group by 
        organization_id
),
        
first_contracts_details as (
    select
        fc.organization_id,
        fc.first_contract_at::date as first_contract_date,
        datediff(day, fc.first_contract_at, c.client_signed_at) as days_client_signature,
        datediff(day, fc.first_contract_at, c.contractor_signed_at) as days_contractor_signature
    from
        first_contracts as fc
    join {{ ref('fact_contracts') }} as c
        on c.organization_id = c.organization_id
        and fc.first_contract_at = c.created_at
),

fincrime_risk_scoring as (
    select
        organization_id,
        salesforce_company_tier,
        has_account_onboarding_manager,
        has_account_owner,
        has_salesforce_account,
        company_linkedin_url_provided,
        personal_linkedin_url_provided,
        company_website_url_provided,
        edd1_review_status,
        edd1_review_status = 'approved' as is_edd1_review_status_approved,
        coalesce(edd1_reject_reason is not null, false) as is_edd1_reject_status_present,
        edd2_review_status,
        edd2_review_status = 'approved' as is_edd2_review_status_approved,
        coalesce(edd2_reject_reason is not null, false) as is_edd2_reject_status_present
    from
        {{ ref ('fincrime_organization_risk_scoring_features') }}
),

target as (
    select
        o.organization_id,
        sum(case when i.due_date::date <= o.created_date + interval '1 month' then 1 else 0 end)
            as invoices_issued_1_month,
        sum(case when i.due_date::date <= o.created_date + interval '3 month' then 1 else 0 end)
            as invoices_issued_3_month,
        sum(case when i.due_date::date <= o.created_date + interval '6 month' then 1 else 0 end)
            as invoices_issued_6_month,
        sum(case when i.due_date::date <= o.created_date + interval '12 month' then 1 else 0 end)
            as invoices_issued_12_month,
        sum(case when i.due_date::date <= o.created_date + interval '1 month'
            and i.paid_at::date > i.due_date::date then 1 else 0 end)
            as invoices_overdue_1_month,
        sum(case when i.due_date::date <= o.created_date + interval '3 month'
            and i.paid_at::date > i.due_date::date then 1 else 0 end)
            as invoices_overdue_3_month,
        sum(case when i.due_date::date <= o.created_date + interval '6 month'
            and i.paid_at::date > i.due_date::date then 1 else 0 end)
            as invoices_overdue_6_month,
        sum(case when i.due_date::date <= o.created_date + interval '12 month'
            and i.paid_at::date > i.due_date::date then 1 else 0 end)
            as invoices_overdue_12_month,
        sum(case when i.due_date::date <= o.created_date + interval '1 month'
            and (datediff('day', i.due_date, i.paid_at) > 14 or i.paid_at is null) then 1 else 0 end)
            as invoices_not_paid_1_month,
        sum(case when i.due_date::date <= o.created_date + interval '3 month'
            and (datediff('day', i.due_date, i.paid_at) > 14 or i.paid_at is null) then 1 else 0 end)
            as invoices_not_paid_3_month,
        sum(case when i.due_date::date <= o.created_date + interval '6 month'
            and (datediff('day', i.due_date, i.paid_at) > 14 or i.paid_at is null) then 1 else 0 end)
            as invoices_not_paid_6_month,
        sum(case when i.due_date::date <= o.created_date + interval '12 month'
            and (datediff('day', i.due_date, i.paid_at) > 14 or i.paid_at is null) then 1 else 0 end)
            as invoices_not_paid_12_month
    from
        organizations as o
        left join {{ ref('base_invoices') }} as i
            on i.organization_id = o.organization_id
    where
        i.type = 'PAYMENT'
        and i.is_parent_invoice = false
        and i.due_date::date between o.created_date and o.created_date + interval '12 month'
    group by o.organization_id
)

select
        o.week,
        o.organization_id,
        o.name,
        o.created_date,
        o.first_payment_date_including_deposits,
        o.days_after_first_payment_including_deposits,
        o.first_deposit_date,
        o.days_after_deposit,
        o.first_payment_date,
        o.days_after_first_payment,
        o.deel_hr_enabled,
        o.is_fake_org,
        o.is_domain_missing,
        o.has_early_invoice_processing,
        o.days_after_msa_signature,
        o.is_billing_country_missing,
        o.is_legal_entity_country_missing,
        o.source,
        o.is_source_inbound,
        o.is_source_outbound,
        o.company_size_segment,
        o.company_segment,
        o.account_csm_segment,
        o.industry,
        o.marketing_channel_first,
        o.marketing_channel_last,
        o.is_first_last_marketing_channel_same,
        od.days_in_onboarding,
        od.is_signed_up_to_deel,
        od.has_company_details_provided,
        od.is_first_contract_created,
        od.is_payment_method_setup,
        od.has_all_onboarding_steps_completed,
        ce.count_company_entities,
        ce.count_individual_entities,
        fcd.first_contract_date,
        datediff(day, o.created_date, fcd.first_contract_date) as days_first_contract_created,
        fcd.days_client_signature,
        fcd.days_contractor_signature,
        frs.salesforce_company_tier,
        frs.has_account_onboarding_manager,
        frs.has_account_owner,
        frs.has_salesforce_account,
        frs.company_linkedin_url_provided,
        frs.personal_linkedin_url_provided,
        frs.company_website_url_provided,
        frs.edd1_review_status,
        frs.is_edd1_review_status_approved,
        frs.is_edd1_reject_status_present,
        frs.edd2_review_status,
        frs.is_edd2_review_status_approved,
        frs.is_edd2_reject_status_present,
        coalesce(t.invoices_issued_1_month, 0) as invoices_issued_1_month,
        coalesce(t.invoices_issued_3_month, 0) as invoices_issued_3_month,
        coalesce(t.invoices_issued_6_month, 0) as invoices_issued_6_month,
        coalesce(t.invoices_issued_12_month, 0) as invoices_issued_12_month,
        coalesce(t.invoices_overdue_1_month, 0) as invoices_overdue_1_month,
        coalesce(t.invoices_overdue_3_month, 0) as invoices_overdue_3_month,
        coalesce(t.invoices_overdue_6_month, 0) as invoices_overdue_6_month,
        coalesce(t.invoices_overdue_12_month, 0) as invoices_overdue_12_month,
        coalesce(div0null(t.invoices_overdue_1_month, t.invoices_issued_1_month), 0) as invoices_overdue_1_month_share,
        coalesce(div0null(t.invoices_overdue_3_month, t.invoices_issued_3_month), 0) as invoices_overdue_3_month_share,
        coalesce(div0null(t.invoices_overdue_6_month, t.invoices_issued_6_month), 0) as invoices_overdue_6_month_share,
        coalesce(div0null(t.invoices_overdue_12_month, t.invoices_issued_12_month), 0) as invoices_overdue_12_month_share,
        coalesce(t.invoices_not_paid_1_month, 0) as invoices_not_paid_1_month,
        coalesce(t.invoices_not_paid_3_month, 0) as invoices_not_paid_3_month,
        coalesce(t.invoices_not_paid_6_month, 0) as invoices_not_paid_6_month,
        coalesce(t.invoices_not_paid_12_month, 0) as invoices_not_paid_12_month,
        coalesce(div0null(t.invoices_not_paid_1_month, t.invoices_issued_1_month), 0) as invoices_not_paid_1_month_share,
        coalesce(div0null(t.invoices_not_paid_3_month, t.invoices_issued_3_month), 0) as invoices_not_paid_3_month_share,
        coalesce(div0null(t.invoices_not_paid_6_month, t.invoices_issued_6_month), 0) as invoices_not_paid_6_month_share,
        coalesce(div0null(t.invoices_not_paid_12_month, t.invoices_issued_12_month), 0) as invoices_not_paid_12_month_share,
        current_timestamp(2) as saved_at
from
    organizations as o
    left join onboarding_details as od
        on o.organization_id = od.organization_id
    left join cnt_entities ce
        on o.organization_id = ce.organization_id
    left join entity_details ed
        on o.organization_id = ed.organization_id
    left join first_contracts_details fcd
        on o.organization_id = fcd.organization_id
    left join fincrime_risk_scoring frs
        on o.organization_id = frs.organization_id
    left join target as t
        on o.organization_id = t.organization_id
