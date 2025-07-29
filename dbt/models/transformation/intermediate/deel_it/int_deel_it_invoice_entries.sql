-- int_deel_it_invoice_entries

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

{% set deferred_invoice_entry_types = (
    'extended_warranty',
    'rental',
    'service_bundle',
    'it_service_desk',
    'app_resale',
    'it_seat',
    'store_and_reuse_customer_owned_storage_fee',
    'byod_storage_fee',
    'saas', 
    'mdm'
) %} -- add any deferred invoice entry types as you wish, but also remember to update the singular test 
-- what is deferred or not, references billable events info: https://docs.google.com/spreadsheets/d/1ZNywLtmqRZFW4YoMTVvQsDTiff4uZFtv5CL-ZEfRFxQ/edit?gid=1337290993#gid=1337290993

with source_stg_invoice_entries as (

    select
        id,
        invoice_id,
        description,
        order_id,
        rental_contract_id,
        purchase_contract_id,
        contract_addon_id,
        invoice_entry_type,
        created_at,
        invoice_time,
        revenue_recognition_start_on,
        revenue_recognition_end_on,
        organization_id,
        billing_entity_id,
        hofy_subsidiary_id,
        price_amount,
        price_currency,
        quantity,
        tax_code,
        tax_vat_code,
        tax_rate,
        tax_amount,
        is_invoiced,
        repayment_plan_id,
        deleted_at,
        is_quote
    from {{ ref('stg_deel_it_public__invoice_entries') }}
    where
        deleted_at is null
        and is_quote = false
        and (organization_id is not null or invoice_entry_type = 'clearance')

),

raw_invoice_entries as (

    select
        id,
        invoice_id,
        description as invoice_description,
        order_id,
        rental_contract_id,
        purchase_contract_id,
        contract_addon_id,
        invoice_entry_type,
        created_at,
        invoice_time,
        -- Error catching: deferred items should use revenue_recognition_start_on (service start) and revenue_recognition_end_on (service end) fields to determine the number of months of service, but if there is none, we should be able to identify them.
        coalesce(
            revenue_recognition_start_on,
            cast(invoice_time as date)
        ) as revenue_recognition_start_on,
        coalesce(
            revenue_recognition_end_on,
            cast(invoice_time as date)
        ) as revenue_recognition_end_on,
        -- Flags for defaulted (replaced) dates on deferred items, checking pre-coalesce values from source_stg_invoice_entries.
        (
            invoice_entry_type in {{ deferred_invoice_entry_types }}
            and revenue_recognition_start_on is null
        ) as is_deferred_and_service_start_date_defaulted,
        (
            invoice_entry_type in {{ deferred_invoice_entry_types }}
            and revenue_recognition_end_on is null
        ) as is_deferred_and_service_end_date_defaulted,
        organization_id,
        billing_entity_id,
        hofy_subsidiary_id,
        price_amount,
        price_currency,
        quantity,
        price_amount * quantity as revenue,
        tax_code,
        tax_vat_code,
        tax_rate,
        tax_amount,
        is_invoiced,
        repayment_plan_id
    from source_stg_invoice_entries

),

dim_months as (

    select distinct date_month
    from {{ ref('int_deel_it_calender') }}

),

non_deferred_entries as (

    select
        id,
        invoice_id,
        invoice_description,
        order_id,
        rental_contract_id,
        purchase_contract_id,
        contract_addon_id,
        invoice_entry_type,
        created_at,
        invoice_time,
        revenue_recognition_start_on,
        revenue_recognition_end_on,
        organization_id,
        billing_entity_id,
        hofy_subsidiary_id,
        price_amount,
        price_currency,
        quantity,
        revenue,
        tax_code,
        tax_vat_code,
        tax_rate,
        tax_amount,
        is_invoiced,
        repayment_plan_id,
        cast(invoice_time as date) as revenue_date,
        revenue as recognized_revenue,
        tax_amount as recognized_tax_amount,
        1 as actual_fanned_months,
        false as is_deferred_and_service_start_date_defaulted,
        false as is_deferred_and_service_end_date_defaulted
    from raw_invoice_entries
    where invoice_entry_type not in {{ deferred_invoice_entry_types }}

),

/*
    DEFERRED ENTRIES BASE CTE
    =========================
    PURPOSE: Calculates service period boundaries for deferred revenue recognition.
    Deferred entries (rentals) require revenue to be recognized over
    the service period rather than at invoicing time.
    BUSINESS LOGIC:
    - Same month: Revenue in service start/end month only
    - Month-end aligned: Revenue through full month of service end
    - Anniversary contracts: Revenue up to month before service end (prevents double-counting)
*/
deferred_entries_base as (

    select
        *,
        date_trunc('month', revenue_recognition_start_on) as date_join_service_start,
        case
            -- Same month service: Revenue recognized in the month of service start/end
            -- Example: Service from 2025-08-10 to 2025-08-25 → Revenue recognized in August 2025
            when date_trunc('month', revenue_recognition_start_on) = date_trunc('month', revenue_recognition_end_on)
                then date_trunc('month', revenue_recognition_end_on)

            -- Month-end aligned contracts: Revenue recognized through the full month of service end
            -- Example: 12-month service from 2025-05-01 to 2026-04-30 → Revenue recognized through April 2026
            when revenue_recognition_end_on = last_day(revenue_recognition_end_on)
                then date_trunc('month', revenue_recognition_end_on)

            -- Anniversary contracts: Revenue recognized up to the month before service end
            -- Example: 24-month rental from 2023-06-15 to 2025-06-14 → Revenue recognized June 2023 through May 2025 (no revenue in June 2025)
            -- First full month: June 2023, Last full month: May 2025. No revenue in June 2025.
            else dateadd(month, -1, date_trunc('month', revenue_recognition_end_on))
        end as date_join_service_end
    from raw_invoice_entries
    where invoice_entry_type in {{ deferred_invoice_entry_types }}

),

deferred_entries_fanned as (

    select
        deb.id,
        deb.invoice_id,
        deb.invoice_description,
        deb.order_id,
        deb.rental_contract_id,
        deb.purchase_contract_id,
        deb.contract_addon_id,
        deb.invoice_entry_type,
        deb.created_at,
        deb.invoice_time,
        deb.revenue_recognition_start_on,
        deb.revenue_recognition_end_on,
        deb.is_deferred_and_service_start_date_defaulted,
        deb.is_deferred_and_service_end_date_defaulted,
        deb.organization_id,
        deb.billing_entity_id,
        deb.hofy_subsidiary_id,
        deb.price_amount,
        deb.price_currency,
        deb.quantity,
        deb.revenue as original_total_revenue,
        deb.tax_code,
        deb.tax_vat_code,
        deb.tax_rate,
        deb.tax_amount as original_total_tax_amount,
        deb.is_invoiced,
        deb.repayment_plan_id,
        dm.date_month as revenue_date,
        count(*) over (partition by deb.id) as actual_fanned_months
    from deferred_entries_base as deb
        inner join dim_months as dm
            on
                deb.date_join_service_start <= dm.date_month
                and deb.date_join_service_end >= dm.date_month

),

deferred_entries_calculated as (

    select
        *,
        (original_total_revenue / actual_fanned_months) as recognized_revenue,
        (original_total_tax_amount / actual_fanned_months) as recognized_tax_amount
    from deferred_entries_fanned

),

unioned_invoice_entries as (

    select
        id,
        invoice_id,
        invoice_description,
        order_id,
        rental_contract_id,
        purchase_contract_id,
        contract_addon_id,
        invoice_entry_type,
        created_at,
        invoice_time,
        organization_id,
        billing_entity_id,
        hofy_subsidiary_id,
        price_amount,
        price_currency,
        quantity,
        recognized_revenue as revenue,
        tax_code,
        tax_vat_code,
        tax_rate,
        recognized_tax_amount as tax_amount,
        is_invoiced,
        repayment_plan_id,
        revenue_date,
        actual_fanned_months,
        is_deferred_and_service_start_date_defaulted,
        is_deferred_and_service_end_date_defaulted,
        revenue_recognition_start_on,
        revenue_recognition_end_on
    from non_deferred_entries

    union all

    select
        id,
        invoice_id,
        invoice_description,
        order_id,
        rental_contract_id,
        purchase_contract_id,
        contract_addon_id,
        invoice_entry_type,
        created_at,
        invoice_time,
        organization_id,
        billing_entity_id,
        hofy_subsidiary_id,
        price_amount,
        price_currency,
        quantity,
        recognized_revenue as revenue,
        tax_code,
        tax_vat_code,
        tax_rate,
        recognized_tax_amount as tax_amount,
        is_invoiced,
        repayment_plan_id,
        revenue_date,
        actual_fanned_months,
        is_deferred_and_service_start_date_defaulted,
        is_deferred_and_service_end_date_defaulted,
        revenue_recognition_start_on,
        revenue_recognition_end_on
    from deferred_entries_calculated

),

invoices as (

    select
        id,
        reference_id,
        status as invoice_status,
        invoicing_subsidiary_id,
        deel_invoice_id,
        invoicing_subsidiary_currency,
        invoicing_subsidiary_exchange_rate
    from {{ ref('stg_deel_it_public__invoices') }}

),

invoice_references as (

    select
        id,
        reference
    from {{ ref('stg_deel_it_public__invoice_references') }}

),

raw_organizations as (

    select
        id,
        name as organization_name,
        id = 'b157266e-9909-4a81-b890-49580129f3e3' as is_deel,
        deel_uuid,
        partner_organization_id,
        (deel_uuid is not null) as is_deel_it_organization
    from {{ ref('stg_deel_it_public__organizations') }}

),

org_size_segments as (

    select
        organization_id,
        company_size_segment
    from {{ ref('int_deel_it_organization_size_segments') }}

),

org_first_orders as (

    select
        organization_id,
        first_order_plus_3_months
    from {{ ref('int_deel_it_org_first_order_date') }}

),

org_handovers as (

    select
        organization_id,
        handover_date
    from {{ ref('int_deel_it_accounts') }}
    where
        organization_id is not null
        and handover_date is not null

),

organizations as (

    select
        raw_organizations.id,
        raw_organizations.organization_name,
        raw_organizations.is_deel,
        raw_organizations.deel_uuid,
        raw_organizations.is_deel_it_organization,
        org_size_segments.company_size_segment,
        org_first_orders.first_order_plus_3_months,
        org_handovers.handover_date,
        raw_organizations.partner_organization_id
    from raw_organizations
        left join org_size_segments
            on raw_organizations.id = org_size_segments.organization_id
        left join org_first_orders
            on raw_organizations.id = org_first_orders.organization_id
        left join org_handovers
            on raw_organizations.id = org_handovers.organization_id

),

addresses as (

    select
        id,
        country_code,
        country_name,
        region,
        is_core,
        state
    from {{ ref('int_deel_it_addresses') }}

),

billing_entities as (

    select
        id,
        billing_entity_name,
        billing_address_id,
        vat_number
    from {{ ref('stg_deel_it_public__billing_entities') }}

),

hofy_subsidiaries as (

    select
        id,
        hofy_subsidiary_name,
        country_code,
        country_name,
        region,
        is_core
    from {{ ref('int_deel_it_subsidiaries') }}

),

fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate
    from {{ ref('int_deel_it_fx_spine') }}

),

two_invoice_entries as (

    select
        invoice_entry_id,
        is_or_could_be_two_invoice as is_two_invoice
    from {{ ref('int_deel_it_two_invoice_entries') }}

),

repayment_plans as (

    select
        id,
        type as repayment_plan_type
    from {{ ref('stg_deel_it_public__repayment_plans') }}

),

invoiced_contracts as (

    select
        invoice_entry_id,
        contract_id,
        payment_schema,
        billing_to_address_id,
        ordered_on
    from {{ ref('int_deel_it_invoice_entry_to_contract') }}

),

revenue_streams as (

    select
        invoice_entry_type,
        revenue_stream_id,
        revenue_stream_name
    from {{ ref('stg_seeds__deel_it_revenue_streams_map') }}

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['uie.id', 'uie.revenue_date']) }} as invoice_entry_id_generated,
        uie.id,
        uie.invoice_id,
        uie.order_id,
        inv.invoice_status,
        inv.deel_invoice_id,
        inv.invoicing_subsidiary_id,
        inv.invoicing_subsidiary_currency,
        inv.invoicing_subsidiary_exchange_rate,
        coalesce(
            inv.invoicing_subsidiary_id is not null
            and uie.invoice_time > date('2025-04-01'),
            false
        ) as has_overlap_at_deel_invoices,
        uie.rental_contract_id,
        uie.purchase_contract_id,
        uie.contract_addon_id,
        uie.invoice_entry_type,
        uie.invoice_description,
        uie.created_at,
        uie.invoice_time,
        cast(uie.invoice_time as date) as invoice_date,
        uie.revenue_date,
        uie.actual_fanned_months,
        uie.is_deferred_and_service_start_date_defaulted,
        uie.is_deferred_and_service_end_date_defaulted,
        uie.revenue_recognition_start_on,
        uie.revenue_recognition_end_on,
        uie.organization_id,
        uie.billing_entity_id,
        uie.hofy_subsidiary_id,
        uie.price_amount,
        uie.price_currency,
        uie.quantity,
        uie.revenue,
        uie.tax_code,
        uie.tax_vat_code,
        uie.tax_rate,
        uie.tax_amount,
        uie.is_invoiced,
        org.organization_name,
        org.company_size_segment,
        org.first_order_plus_3_months,
        org.handover_date,
        org.is_deel,
        org.deel_uuid,
        org.is_deel_it_organization,
        org.partner_organization_id,
        be.billing_entity_name,
        be.vat_number,
        hs.hofy_subsidiary_name,
        coalesce(
            fx_gbp.apply_on,
            uie.invoice_time
        ) as exchange_rate_date,
        fx_gbp.rate as exchange_rate_from_local_currency_to_gbp,
        fx_usd.rate as exchange_rate_from_local_currency_to_usd,
        fx_eur.rate as exchange_rate_from_local_currency_to_eur,
        round(
            uie.revenue * fx_gbp.rate,
            2
        ) as revenue_gbp,
        round(
            uie.revenue * fx_usd.rate,
            2
        ) as revenue_usd,
        round(
            uie.revenue * fx_eur.rate,
            2
        ) as revenue_eur,
        ic.contract_id,
        ic.payment_schema,
        ic.ordered_on,
        ir.reference as invoice_reference,
        tie.is_two_invoice,
        case
            when coalesce(tie.is_two_invoice, false) then 'Already TWO Funded'
            when ba.country_code in ('US', 'GB', 'NL', 'SE') then 'Could be TWO Funded'
            else 'Cannot be TWO Funded'
        end as invoice_two_funding_status,
        coalesce(eua.country_code, hs.country_code) as end_user_country_code,
        coalesce(eua.country_name, hs.country_name) as end_user_country_name,
        eua.state as end_user_address_state,
        coalesce(eua.region, hs.region) as end_user_country_region,
        coalesce(eua.is_core, hs.is_core) as is_end_user_country_core,
        ba.country_code as billing_entity_country_code,
        ba.country_name as billing_entity_country_name,
        ba.state as billing_entity_address_state,
        ba.region as billing_entity_country_region,
        ba.is_core as is_billing_entity_country_core,
        uie.repayment_plan_id,
        rp.repayment_plan_type,
        case
            when ic.ordered_on >= '2024-05-01'
                then
                    case
                        when ic.ordered_on > org.first_order_plus_3_months
                            then 'returning'
                        else 'new'
                    end
            when ic.ordered_on > org.handover_date
                then 'returning'
            else 'new'
        end as new_revenue_type,
        rs.revenue_stream_id,
        rs.revenue_stream_name,
        case
            when uie.invoice_entry_type in ('rental', 'purchase')
                then 'equipment_ordering'
            when
                uie.invoice_entry_type in (
                    'extended_warranty', 'rental', 'service_bundle', 'it_service_desk', 'app_resale', 'it_seat',
                    'store_and_reuse_customer_owned_storage_fee', 'byod_storage_fee', 'saas', 'mdm'
                )
                then 'support_services'
            when
                uie.invoice_entry_type in (
                    'service_bundle', 'extended_warranty', 'replacement', 'repair', 'repair_with_parts',
                    'express_shipping', 'device_unlock_fee', 'custom_shipping',
                    'shipping', 'packaging', 'assembled_delivery', 'custom_sourcing',
                    'redistribution_fee', 'credit_note', 'single_item_fee'
                )
                then 'support_services'
            when uie.invoice_entry_type in ('saas', 'app_resale', 'it_seat')
                then 'saas'
            when
                uie.invoice_entry_type in (
                    'store_and_reuse_fee', 'store_and_reuse_customer_owned_fee',
                    'store_and_reuse_customer_owned_storage_fee', 'non_hofy_device_charge',
                    'clearance', 'certified_data_erasure', 'laptop_config',
                    'byod_storage_fee', 'byod_activation_fee', 'accessory_replacement',
                    'repair_with_parts'
                )
                then 'lifecycle_management'
            when uie.invoice_entry_type = 'mdm'
                then 'mdm'
            when uie.invoice_entry_type = 'it_service_desk'
                then 'service_desk'
            when uie.invoice_entry_type in ('cancellation', 'end_of_contract_purchase')
                then 'cancellation'
            when uie.invoice_entry_type = 'other'
                then 'other'
        end as service_category
    from unioned_invoice_entries as uie
        left join invoices as inv
            on uie.invoice_id = inv.id
        left join invoice_references as ir
            on inv.reference_id = ir.id
        left join organizations as org
            on uie.organization_id = org.id
        left join billing_entities as be
            on uie.billing_entity_id = be.id
        left join addresses as ba
            on be.billing_address_id = ba.id
        left join hofy_subsidiaries as hs
            on uie.hofy_subsidiary_id = hs.id
        left join fx_rates as fx_gbp
            on
                date_trunc('day', uie.invoice_time) = fx_gbp.apply_on
                and uie.price_currency = fx_gbp.from_currency
                and fx_gbp.to_currency = 'GBP'
        left join fx_rates as fx_usd
            on
                date_trunc('day', uie.invoice_time) = fx_usd.apply_on
                and uie.price_currency = fx_usd.from_currency
                and fx_usd.to_currency = 'USD'
        left join fx_rates as fx_eur
            on
                date_trunc('day', uie.invoice_time) = fx_eur.apply_on
                and uie.price_currency = fx_eur.from_currency
                and fx_eur.to_currency = 'EUR'
        left join invoiced_contracts as ic
            on uie.id = ic.invoice_entry_id
        left join addresses as eua
            on ic.billing_to_address_id = eua.id
        left join two_invoice_entries as tie
            on uie.id = tie.invoice_entry_id
        left join repayment_plans as rp
            on uie.repayment_plan_id = rp.id
        left join revenue_streams as rs
            on uie.invoice_entry_type = rs.invoice_entry_type

)

select *
from final
