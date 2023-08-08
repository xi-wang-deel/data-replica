-- stg_salesforce_deel__opportunities.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        -- IDs
        id as opportunity_id,
        owner_id as opportunity_owner_id,
        account_id,
        contact_id as opportunity_main_contact_id,
        sdr_owner_user_c as opportunity_sdr_owner_id,

        -- Strings
        name as opportunity_name,
        sdr_owner_c as sdr_owner_email,
        type as opportunity_type,
        stage_name,
        loss_reason_c as lost_reason,
        sub_loss_reason_c as lost_sub_reason,
        loss_detail_c as loss_detail,
        lead_source as opportunity_lead_source,
        potential_to_close_c as forecasting_category,

        -- Booleans
        is_won,

        -- Numeric
        expected_contractors_c as num_expected_ic,
        expected_ftes_c as num_expected_eor,
        amount as expected_mrr,

        -- Timestamps
        created_date as opportunity_created_at,
        first_demo_date_c as first_demo_date,
        sales_qualified_date_c as sales_qualified_date,
        close_date as opportunity_close_date

    from -- raw.salesforce.opportunity
        {{ source('salesforce', 'opportunity') }}

    where not is_deleted
        and not _fivetran_deleted
)

select *
from final
