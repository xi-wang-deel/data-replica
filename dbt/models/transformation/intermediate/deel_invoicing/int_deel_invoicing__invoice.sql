--int_deel_invoicing__invoice.sql
{{
  config(
    materialized = 'table',
    schema = 'deel_invoicing',
    tags = ['deel_invoicing']
  )
}}

with invoices as (
    select * from {{ ref('stg_deel_invoicing__invoice') }}
),

-- getting business emails of the external clients
business_emails as (
    select
        business_name,
        email as recipient_email
    from {{ ref('stg_sorted_public__business_customer') }}
    qualify row_number() over(partition by business_name order by created_at asc) = 1
),

-- joining with external invoices
invoices_with_emails as (
    select
        i.*,
        b.recipient_email
    from invoices i
        left join business_emails as b
            on i.recipient_name = b.business_name
),

-- External Client Becomes Deel Client
deel_client as (
    select
        name,
        created_date,
        poc_email
    from {{ ref('dim_organization') }}
    qualify row_number() over(partition by name order by created_date asc) = 1
),

-- External Client Becomes SF Lead
-- and External Client Interacted With Deel Marketing Tools After Receiving The Invoice (But Not a Deel Client yet)
salesforce_prospects as (
    select
        prospect_company,
        email,
        prospect_created_at,
        is_won,
        lead_source_type
    from {{ ref('int_salesforce_prospects') }}
    qualify row_number() over(partition by prospect_company order by prospect_created_at asc) = 1
),

-- External Client Is Non-Closed SF Qualified Lead
salesforce_model as (
    select
        account_name,
        lead_email,
        account_created_date
    from {{ ref('salesforce_model') }}
    where true and stage_name not in ('Closed Won')
    qualify row_number() over(partition by account_name order by account_created_date asc) = 1
),

final as (
    select
        -- IDs
        i.invoice_id,
        i.issuer_vat_id,
        i.issuer_id,
        i.issuer_tax_id,
        i.recipient_tax_id,

        -- Strings
        i.tax_amount,
        i.footer,
        i.description,
        i.language,
        i.issuer_email,
        i.currency,
        i.issuer_billing_address,
        i.issuer_phone,
        i.payment_method,
        i.issuer_name,
        i.use_case,
        i.filename,
        i.invoice_number_override,
        i.recipient_name,
        o.name as org_company_name,
        i.recipient_email,

        -- Numerics
        i.amount_remaining,
        i.total,
        i.amount_due,
        i.sub_total,
        i.sequencing_index,

        -- Booleans
        i.paid as is_paid,
        coalesce(o.name is not null or o2.poc_email is not null, false) as has_become_deel_client,
        coalesce(sp.prospect_company is not null or sp2.email is not null, false) as has_become_sf_lead,
        coalesce(sm.account_name is not null or sm2.lead_email is not null, false) as is_non_closed_sf_qualified_lead,
        iff((not sp.is_won or not sp2.is_won) and (sp.lead_source_type = 'Inbound' or sp2.lead_source_type = 'Inbound'),
                coalesce(sp.prospect_company is not null or sp2.email is not null, false), false) as has_marketing_interaction_but_not_deel_client,

        -- Dates
        i.due_date,

        -- Timestamps
        i.created_at,
        i.updated_at,
        i.voided_at,
        i.issued_at,

        -- Semi-structured data
        i.recipient_billing_address

    from invoices_with_emails i

        -- External Client Becomes Deel Client
        left join deel_client o
            on (lower(i.recipient_name) = lower(o.name)) and i.created_at < o.created_date
        left join deel_client o2
            on (lower(i.recipient_email) = lower(o2.poc_email)) and i.created_at < o2.created_date

        -- External Client Becomes SF Lead
        left join salesforce_prospects sp
            on lower(i.recipient_name) = lower(sp.prospect_company) and i.created_at < sp.prospect_created_at
        left join salesforce_prospects sp2
            on i.recipient_email = sp2.email and i.created_at < sp2.prospect_created_at

        -- External Client Is Non-Closed SF Qualified Lead
        left join salesforce_model sm
            on lower(i.recipient_name) = lower(sm.account_name) and i.created_at > sm.account_created_date
        left join salesforce_model sm2
            on i.recipient_email = sm2.lead_email and i.created_at > sm.account_created_date

)

select *
from final
