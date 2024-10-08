-- stg_salesforce_deel__deal_hub_quote_workflows.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
) }}

with final as (
    select
        -- IDs
        id as dealhub_workflow_id,
        deal_hub_quote_c as quote_id,
        deal_hub_user_c as dealhub_workflow_user_id,

        -- Strings
        deal_hub_user_name_c as dealhub_workflow_user_name,
        deal_hub_comment_c as dealhub_workflow_comment,
        deal_hub_reasons_c as dealhub_workflow_reasons,
        deal_hub_status_c as dealhub_workflow_status,
        split_part(deal_hub_comment_c, 'Quote was approved by ', 2) as auto_approver,

        -- Booleans
        dealhub_workflow_comment like '%automatically approved%' as is_auto_approved,

        -- Timestamps
        created_date as dealhub_workflow_created_at,
        deal_hub_status_date_c as dealhub_workflow_status_changed_at

    from
        {{ source('salesforce','deal_hub_deal_hub_quote_workflow_c') }}
    where
        is_deleted = false
        and _fivetran_deleted = false
)

select * from final
