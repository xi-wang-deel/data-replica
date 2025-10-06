-- int_salesforce_opportunities_daily.sql

{{ config(
    schema = 'salesforce',
    materialized = 'incremental',
    transient = false,
    unique_key = 'opportunity_date_id',
    on_schema_change = 'sync_all_columns',
    tags = ['daily']
) }}

with opportunities as (
    select *
    from {{ ref('stg_salesforce_deel__opportunities_daily') }}

    {% if is_incremental() %}
        where partition_date > (select max(a.partition_date) from {{ this }} as a)
    {% endif %}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['id', 'partition_date']) }} as opportunity_date_id,
        id as opportunity_id,
        owner_id as opportunity_owner_id,
        contact_id as opportunity_main_contact_id,
        sdr_owner_user_c as opportunity_sdr_owner_id,
        main_poc_c as main_poc_contact_id,
        account_csm_manager_c as account_csm_manager_id,
        sdr_owner_user_c as sdr_owner_id,

        -- Strings
        stage_name,
        upper(deal_room_status_c) as deal_room_status,
        coalesce(
            nullif(qualifying_source_category_c, 'Other'),
            'no_qualifying_source_category_attributed'
        ) as qualifying_source_category,
        -- horseman from Opp is not used directly but rather derived from qualifying_source_category
        case
            when qualifying_source_category in ('Inbound Marketing Direct', 'Inbound Product', 'Direct Website Demo', 'In-App Demo', 'Self Sign Up')
                then 'Marketing'
            when qualifying_source_category in ('Outbound AE', 'AE Outbound')
                then 'AE'
            when
                qualifying_source_category in (
                    'Outbound SDR', 'Inbound Marketing Influenced', 'Inbound Marketing Influenced Demo',
                    'Inbound Partner Influenced', 'SDR Outbound', 'Marketing Influenced', 'Partner Influenced', 'CS Influenced'
                )
                then 'SDR'
            when qualifying_source_category in ('Inbound Partner', 'Partner Demo', 'Partner Referral')
                then 'Partner'
            when qualifying_source_category = 'CS Direct'
                then 'CS'
            else 'no_qualifying_horseman_attributed'
        end as horseman,
        deal_type_c as deal_type,
        partner_lead_source_c as partner_lead_source,

        -- Numeric
        loyalty_credits_c as loyalty_credits,

        -- Booleans
        order_form_c as has_order_form,

        -- Dates
        sales_qualified_date_c as sales_qualified_date,
        partition_date
    from opportunities
)

select * from final
