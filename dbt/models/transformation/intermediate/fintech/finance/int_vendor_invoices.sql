-- int_vendor_invoices

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with int_treasury_vendors as (
    select *
    from {{ ref('int_treasury_vendors') }}
    qualify
        -- vendor_id not unique in int_treasury_vendors, these cases have more than one bank account
        row_number()
            over (partition by vendor_id order by iff(vendor_bank_account_status = 'ACTIVE', 1, 0) desc, iff(vendor_status = 'ACTIVE', 1, 0) desc)
        = 1
),

int_vendor_bills as (
    select *
    from {{ ref('int_vendor_bills') }}
),

int_vendor_bills_approved as ( /* only valid bill status */
    select *
    from int_vendor_bills
    where
        status in ('APPROVED', 'PAID', 'PROCESSING', 'PENDING_APPROVAL')
),

int_vendor_payments as (
    select *
    from {{ ref('int_vendor_payments') }}
    qualify
        /* dupes due the vendor_credit_id, 5 cases in 2025-08 */
        row_number() over (partition by vendor_payment_id, vendor_bill_id order by created_at desc) = 1
),

vendor_bank_accounts as (
    select *
    from {{ ref('stg_deel_treasury__vendor_bank_accounts') }}
    where
        status in ('ACTIVE')
    qualify
        row_number() over (partition by vendor_id order by created_at desc) = 1 /*vendors with more than 1 currency*/
),

treasury_legal_entities as (
    select *
    from {{ ref('stg_deel_treasury__legal_entities') }}
),

ap_mappings as (
    select *
    from {{ ref('stg_deel_treasury__ap_mappings') }}
),

int_treasury_account as (
    select *
    from {{ ref('int_treasury_account') }}
),

int_vendor_bills_approved_joined as (
    select
        -- IDs
        b.vendor_bill_id,
        b.vendor_payment_id,
        p.financial_transaction_id,
        coalesce(b.deel_legal_entity_id, p.deel_legal_entity_id) as deel_legal_entity_id,
        coalesce(p.debtor_financial_account_id, apm1.financial_account_id, apm2.financial_account_id) as financial_account_id,
        p.beneficiary_vendor_bank_account_id,
        b.netsuite_id as bill_netsuite_id,
        b.vendor_id,
        p.client_ref as vendor_client_ref,

        -- Strings
        b.status as bill_status,
        p.status as vendor_payment_status,
        tle.country as legal_entity_country,
        tle.legal_name as legal_entity_name,
        ta.name as financial_account_name,
        p.payment_type,
        b.currency as bill_currency,
        p.currency as payment_currency,
        v.currency as vendor_currency,
        b.reference as bill_reference,
        b.memo as bill_memo,
        p.memo as vendor_memo,
        v.company_name as vendor_company_name,
        v.vendor_status,
        v.country as vendor_country,
        vb.currency as vendor_bank_currency,
        vb.country as vendor_bank_country,

        -- Numerics
        b.amount_total as bill_amount_total_lc,
        bill_amount_total_lc * b.exchange_rate as bill_amount_total_usd,
        p.credit_amount_total_lc,
        p.credit_amount_total_usd,
        p.credit_amount_unapplied_total_lc,
        p.credit_amount_unapplied_total_usd,
        p.amount_total_from_bills_lc,
        p.amount_total_from_bills_usd,
        p.amount_total_from_credits_lc,
        p.amount_total_from_credits_usd,

        -- Booleans
        bill_status in ('APPROVED', 'PAID') as is_approved_bill,
        bill_netsuite_id is not null as has_netsuite_bill,
        p.financial_transaction_id is not null as has_financial_transaction,
        b.is_synced_from_netsuite,
        p.vendor_payment_id is not null as has_payment_join,
        bill_currency = payment_currency as is_same_currency_bill_payment,
        payment_currency = vendor_currency as is_same_currency_payment_vendor,
        vendor_country = legal_entity_country as is_same_country_le_vendor,
        vendor_bank_country = legal_entity_country as is_same_country_le_vendor_bank,
        vb.vendor_id is not null as is_vendor_with_bank_details,

        -- Dates
        b.due_date as bill_due_date,
        b.posting_period as bill_posting_period,
        b.issued_at as bill_issued_at,
        b.created_at as bill_created_at,
        p.authorized_at as vendor_authorized_at,
        p.created_at as vendor_created_at,
        p.updated_at as vendor_updated_at,
        p.first_failed_at as vendor_first_failed_at
        -- Timestamps
        -- Semi-structured data

    from int_vendor_bills_approved as b
        left join int_vendor_payments as p
            on
                b.vendor_payment_id = p.vendor_payment_id
                and b.vendor_bill_id = p.vendor_bill_id

        left join int_treasury_vendors as v
            on b.vendor_id = v.vendor_id
        left join vendor_bank_accounts as vb
            on b.vendor_id = vb.vendor_id

        left join treasury_legal_entities as tle
            on coalesce(b.deel_legal_entity_id, p.deel_legal_entity_id) = tle.treasury_legal_entity_id

        /* try 2 joins:
            (i) using the ap_mapping_id that's more reliable but only exists when there's a payment_id or
            (ii) using the account mapping currency and entity */
        left join ap_mappings as apm1
            on p.ap_mapping_id = apm1.ap_mapping_id
        left join ap_mappings as apm2
            on
                coalesce(b.deel_legal_entity_id, p.deel_legal_entity_id) = apm2.deel_legal_entity_id
                and b.currency = apm2.currency

        left join int_treasury_account as ta
            on coalesce(p.debtor_financial_account_id, apm1.financial_account_id, apm2.financial_account_id) = ta.financial_account_id

),

final as (
    select
        -- IDs
        vendor_bill_id,
        vendor_payment_id,
        financial_transaction_id,
        deel_legal_entity_id,
        financial_account_id,
        beneficiary_vendor_bank_account_id,
        bill_netsuite_id,
        vendor_id,
        vendor_client_ref,

        -- Strings
        case
            when is_same_country_le_vendor_bank = true then 'domestic'
            when is_same_country_le_vendor_bank = false then 'cross_border'
            else 'N/A'
        end as payment_route_type,
        case
            when
                has_payment_join and is_approved_bill and has_netsuite_bill and has_financial_transaction and is_synced_from_netsuite
                then '1.0 perfect payment'
            when
                has_payment_join and is_approved_bill and has_netsuite_bill and has_financial_transaction and is_synced_from_netsuite = false
                then '1.1 payment not netsuite synced'
            when
                has_payment_join and is_approved_bill and has_netsuite_bill and has_financial_transaction = false and is_synced_from_netsuite
                then '2.1 approved bill without financial transaction | ns synced'
            when
                has_payment_join and is_approved_bill and has_netsuite_bill and has_financial_transaction = false and is_synced_from_netsuite = false
                then '2.2 approved bill without financial transaction | not ns synced'

            when has_payment_join = true and is_approved_bill = true then '3.1 with payment join | approved bill'
            when has_payment_join = true and is_approved_bill = false then '3.2 with payment join | not approved bill'

            when
                has_payment_join = false and is_approved_bill and is_synced_from_netsuite = false
                then '4.1 without payment join | approved bill | not ns synced'
            when
                has_payment_join = false
                and is_approved_bill
                and is_synced_from_netsuite = true
                and has_netsuite_bill = false
                and bill_due_date > current_date()
                then '4.2 without payment join | approved bill | netsuite synced | without bill_id | before due date'
            when
                has_payment_join = false and is_approved_bill and is_synced_from_netsuite = true and is_vendor_with_bank_details = false
                then '4.2 without payment join | approved bill | netsuite synced | without vendor bank details'
            when
                has_payment_join = false and is_approved_bill and is_synced_from_netsuite = true
                then '4.3 without payment join | approved bill | netsuite synced'
            when
                has_payment_join = false and is_approved_bill and is_synced_from_netsuite = true and has_netsuite_bill = false
                then '4.3 without payment join | approved bill | netsuite synced | without bill_id'
            when has_payment_join = false and is_approved_bill = false then '4.4 without payment join | not approved bill'
        end as match_case_description,
        bill_status,
        vendor_payment_status,
        legal_entity_country,
        legal_entity_name,
        financial_account_name,
        payment_type,
        bill_currency,
        payment_currency,
        vendor_currency,
        bill_reference,
        bill_memo,
        vendor_memo,
        vendor_company_name,
        vendor_status,
        vendor_country,
        vendor_bank_currency,
        vendor_bank_country,
        bill_amount_total_lc,
        bill_amount_total_usd,
        credit_amount_total_lc,
        credit_amount_total_usd,
        credit_amount_unapplied_total_lc,
        credit_amount_unapplied_total_usd,
        amount_total_from_bills_lc,
        amount_total_from_bills_usd,
        amount_total_from_credits_lc,
        amount_total_from_credits_usd,
        -- Booleans
        is_approved_bill,
        has_netsuite_bill,
        has_financial_transaction,
        is_synced_from_netsuite,
        has_payment_join,
        is_same_currency_bill_payment,
        is_same_currency_payment_vendor,
        is_same_country_le_vendor,
        is_same_country_le_vendor_bank,
        is_vendor_with_bank_details,
        -- Dates
        bill_due_date,
        bill_posting_period,
        -- Timestamps
        bill_issued_at,
        bill_created_at,
        vendor_authorized_at,
        vendor_created_at,
        vendor_updated_at,
        vendor_first_failed_at
        -- Semi-structured data

    from int_vendor_bills_approved_joined
)

select *
from final
