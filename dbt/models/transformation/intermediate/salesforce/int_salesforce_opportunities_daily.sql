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
        {{ dbt_utils.generate_surrogate_key(['id', 'partition_date']) }} as opportunity_date_id,
        id as opportunity_id,
        owner_id as opportunity_owner_id,
        contact_id as opportunity_main_contact_id,
        sdr_owner_user_c as opportunity_sdr_owner_id,
        stage_name,
        upper(deal_room_status_c) as deal_room_status,
        coalesce(
            nullif(qualifying_source_category_c, 'Other'),
            'no_qualifying_source_category_attributed'
        ) as qualifying_source_category,
        main_poc_c as main_poc_contact_id,
        account_csm_manager_c as account_csm_manager_id,
        sdr_owner_user_c as sdr_owner_id,
        sales_qualified_date_c as sales_qualified_date,
        partition_date
    from opportunities
)

select * from final
