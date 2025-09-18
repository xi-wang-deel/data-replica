-- int_sales_crediting_bookings_live_outbound.sql
{{ config(
    materialized='incremental',
    schema='sales',
    tags=['hourly'],
    unique_key='uid',
    incremental_strategy='merge',
    on_schema_change='sync_all_columns',
    transient=false
) }}

/*
* In this model creates a flag to assign the records that should go to the outbound table
* Once we're past the 3rd business day, all records of the previous month should stop updating
* therefore it filters then out if we're past the 3rd business day
*/

with
third_business_day as ( -- This CTE retrieves the 3rd business day of the current month
    select date as third_business_day
    from {{ ref('int_date') }}
    where
        dayofweekiso(date) not in (6, 7) -- Get only weekdays
        and date_trunc('month', date) = date_trunc('month', current_date)
    qualify row_number() over (order by date) = 3 -- Get the 3rd business day
),

outbound_bookings as ( -- This CTE selects the required columns and only the latest record of each uid in the snapshot
    select
        uid,
        is_credited,
        is_superseding,
        is_product_credit_eligible,
        is_signed,
        is_closed_won,
        is_synced,
        is_payment_initiated,
        has_valid_contract,
        crediting_month,
        organization_id,
        company_name,
        opportunity_id,
        quote_number,
        quote_status,
        prepaid_contract_ids,
        crediting_owner_type,
        quote_payment_frequency,
        quote_agreement_term,
        product_name_sfdc,
        product_category_comp,
        product_credit_type,
        is_product_sor,
        closed_won_date,
        signed_date,
        first_contract_created_date,
        first_payment_date,
        crediting_date,
        year_1,
        year_2,
        year_3,
        year_4,
        year_5,
        crediting_owner_id,
        crediting_owner_name,
        crediting_owner_email,
        coalesce(dbt_valid_to, dbt_valid_from) as updated_at,
        iff(dbt_valid_to is not null, true, false) as is_deleted_uid
    from {{ ref('export_deel_snowflake__sales_crediting_bookings_live') }}
    qualify (row_number() over (partition by uid order by dbt_valid_from desc) = 1) -- this is used to pull in the updated and deleted uids
),

-- Only available during incremental runs
-- This is needed to filter out past records that have changed to the current month
old as (
    {% if is_incremental() %}
        select
            uid,
            crediting_month as old_crediting_month,
            is_included_in_outbound as old_is_included_in_outbound
        from {{ this }}
    {% else %}
        select
            null::varchar as uid,
            null::date as old_crediting_month,
            true as old_is_included_in_outbound
        where false
    {% endif %}
),

final as ( -- CTE that defines which records should be sent out to the outbound table
    select
        bks.*,
        cr.is_mass_change, -- Detects if the change rate is below the threshold
        case
            -- Past months update block
            when
                (old.old_crediting_month < bks.crediting_month and current_date > tbd.third_business_day)
                or old.old_is_included_in_outbound = false
                then false
            when bks.crediting_month = date_trunc('month', current_date) - interval '1 month' and current_date <= tbd.third_business_day
                then true
            when bks.crediting_month = date_trunc('month', current_date)
                then true
            else false
        end as is_included_in_outbound
    from outbound_bookings as bks
        left join old -- used to check the existing crediting month before update
            on bks.uid = old.uid
        cross join {{ ref('mnt_sales_crediting_bookings_change_rate') }} as cr
        cross join third_business_day as tbd
)

select * from final
