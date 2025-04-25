-- int_client_intelligence_account_product_monthly.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['salesforce'],
    cluster_by = ['reporting_month'],
) }}

with base as (
    select
        date_trunc(month, spine.reporting_date)::date as reporting_month,
        spine.organization_id,
        acc.salesforce_accounts_id as salesforce_account_id,
        spine.business_unit,
        spine.primary_product_code
    from {{ ref('int_organization_product_spine_daily') }} as spine
        -- we want in CIC models only the accounts that are in the salesforce
        inner join {{ ref('stg_deel_public__salesforce_accounts') }} as acc on spine.organization_id::varchar = acc.organization_id::varchar
    where spine.is_month_last_day_or_now > 0
),

compute_order_form_metrics as (
    select
        base.*,

        exists(
            select 1
            from {{ ref('int_order_form_line_items') }} as ofli
            where
                base.organization_id::varchar = ofli.organization_id::varchar
                and base.business_unit = coalesce(ofli.business_unit, 'no_business_unit_attributed')
                and base.primary_product_code = coalesce(ofli.primary_product_code, 'no_primary_product_attributed')
                and base.reporting_month >= ofli.line_item_start_month
                and base.reporting_month <= ofli.line_item_end_month
                and ofli.has_valid_contract = true
        ) as has_active_order_form,

        exists(
            select 1
            from {{ ref('int_order_form_line_items') }} as ofli
            where
                base.organization_id::varchar = ofli.organization_id::varchar
                and base.business_unit = coalesce(ofli.business_unit, 'no_business_unit_attributed')
                and base.primary_product_code = coalesce(ofli.primary_product_code, 'no_primary_product_attributed')
                and base.reporting_month >= date_trunc(month, ofli.signed_date)
                and base.reporting_month < ofli.line_item_start_month
                and ofli.has_valid_contract = true
        ) as has_signed_order_form
    from base
)

select
    {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id', 'business_unit',
        'primary_product_code']) }} as unique_key,
    reporting_month,
    organization_id,
    salesforce_account_id,
    business_unit,
    primary_product_code,
    has_active_order_form,
    has_active_order_form or has_signed_order_form as has_active_or_signed_order_form
from compute_order_form_metrics
