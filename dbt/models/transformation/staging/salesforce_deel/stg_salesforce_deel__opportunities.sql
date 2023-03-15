{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

select
    id as opportunity_id,
    owner_id as opportunity_owner_id,
    account_id,
    contact_id as main_contact_id,
    sdr_owner_user_c as sdr_owner_id,
    name as opportunity_name,
    sdr_owner_c as sdr_owner_email,
    type as opportunity_type,
    stage_name,
    is_won,
    expected_contractors_c as num_expected_ic,
    expected_ftes_c as num_expected_eor,
    loss_reason_c as lost_reason,
    sub_loss_reason_c as lost_sub_reason,
    created_date as opportunity_created_at,
    sales_qualified_date_c as sales_qualified_date,
    close_date as opportunity_close_date

from -- raw.salesforce.opportunity
    {{ source('salesforce', 'opportunity') }}

where is_deleted = false
