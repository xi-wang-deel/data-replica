-- int_sales_standalone_mobility_crediting_arr.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['daily']
) }}

with mobility_invoices_and_payment_plans as (
    select * from {{ ref('int_mobility_invoices') }}
    where
        payment_status not in ('REJECTED', 'REMOVED')
        and invoice_paid_date is not null
),

line_items as (
    select
        quote_id,
        sum(case when quote_item_type_name != 'Government Fees' then quote_item_usd_amount else 0 end) as quote_amount_usd_excl_govfees,
        coalesce(sum(quote_item_usd_amount), 0) as quote_amount_usd_inc_govfees,
        quote_amount_usd_excl_govfees / quote_amount_usd_inc_govfees as proportion_exc_gov_fees -- used to remove gov fees from the crediting amounts
    from {{ ref('int_mobility_process_quote_items') }}
    group by all
    having quote_amount_usd_inc_govfees > 0

),

paid_quotes as (
    select
        pp.process_id,
        pp.quote_id,
        q.created_by,
        pp.invoice_id,
        pp.invoice_paid_date,
        (pp.total_invoice_amount_usd * ili.proportion_exc_gov_fees) as total_invoice_excl_gov_fees -- we need to remove the government fees from the payment plans as well as single paid invoices
    from mobility_invoices_and_payment_plans as pp

        inner join line_items as ili
            on pp.quote_id = ili.quote_id

        left join {{ ref('int_mobility_process_quotes') }} as q
            on pp.quote_id = q.quote_id
),

eor_mob_fees as (
    select
        contract_id::string as contract_id,
        max(credited_arr) as max_crediting_arr
    from {{ ref('int_sales_my_sales_arrs') }}
    where
        crediting_value_rule = 'eor_mobility'
        and is_credited
    group by all
),

working as (
    select
        mc.applicant_name,
        mc.case_id,
        p.process_id,
        mc.case_type_name,
        q.created_by as credit_owner_profile_uuid,
        su.user_id as crediting_owner_id,
        ip.name as crediting_owner_name,
        ip.email as crediting_owner_email,
        mc.salesforce_url,
        p.process_type_name as product,
        c.contract_id::string as contract_id,
        c.eor_contract_id,
        q.invoice_paid_date as crediting_date,
        q.total_invoice_excl_gov_fees,
        q.invoice_id,
        q.quote_id,
        d.country as visa_application_country,
        d.support_type as visa_application_support_type,
        iff(emb.contract_id is not null, true, false) as is_eor_mob_credited,
        coalesce(emb.max_crediting_arr, 0) as eor_mob_fee

    from {{ ref('int_mobility_cases') }} as mc

        inner join {{ ref('int_mobility_processes') }} as p
            on mc.case_id = p.case_id

        inner join paid_quotes as q
            on p.process_id = q.process_id

        left join {{ ref('stg_deel_mobility__document_types') }} as d
            on mc.document_type_id = d.document_type_id

        left join {{ ref('int_contracts') }} as c
            on mc.contract_oid = c.contract_oid

        left join {{ ref('int_profile') }} as ip
            on q.created_by = ip.profile_uuid

        left join {{ ref('stg_salesforce_deel__users') }} as su
            on ip.email = su.email

        left join eor_mob_fees as emb
            on c.contract_id::string = emb.contract_id
    where crediting_date is not null

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['contract_id', 'process_id', 'credit_owner_profile_uuid', 'crediting_date']) }} as uid,
        contract_id,
        process_id,
        crediting_owner_id,
        crediting_owner_name,
        applicant_name as case_name,
        crediting_owner_email,
        crediting_date,
        date_trunc(month, crediting_date) as crediting_month,
        'eor_mobility_standalone' as crediting_value_rule,
        is_eor_mob_credited,
        round(sum(total_invoice_excl_gov_fees) + max(eor_mob_fee), 2) as crediting_arr,
        round((crediting_arr / 12), 2) as crediting_mrr
    from working
    group by all
)

select * from final
