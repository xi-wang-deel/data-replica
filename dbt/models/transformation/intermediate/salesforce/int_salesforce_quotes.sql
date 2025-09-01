-- int_salesforce_quotes

{{ config(
    schema = 'salesforce',
    materialized = 'table',
    tags = ['salesforce']
    )
}}

with quotes as (
    select * from {{ ref('stg_salesforce_deel__quotes') }}
),

approval_workflows as (
    select * from {{ ref('stg_salesforce_deel__deal_hub_quote_workflows') }}
),

quotes_approvals as (
    select
        {{ dbt_utils.generate_surrogate_key(['quotes.quote_id', 'approval_workflows.dealhub_workflow_id']) }} as unique_key,
        -- IDs
        quotes.quote_id,
        quotes.opportunity_id,
        quotes.quote_number,
        quotes.dealhub_quote_id,
        quotes.quote_owner_id,
        approval_workflows.dealhub_workflow_id,
        approval_workflows.dealhub_workflow_user_id,

        -- Strings
        quotes.quote_name,
        quotes.quote_status,
        quotes.quote_agreement_term,
        quotes.discount_justification,
        quotes.discount_rationale,
        quotes.deal_type,
        quotes.quote_payment_frequency,
        quotes.quote_payment_term,
        approval_workflows.dealhub_workflow_user_name,
        approval_workflows.dealhub_workflow_comment,
        approval_workflows.dealhub_workflow_reasons,
        approval_workflows.dealhub_workflow_status,
        approval_workflows.auto_approver,
        quotes.supersede_reason_description,
        quotes.currency_code,

        -- Numerics
        quotes.quote_discount,
        count(*) over (partition by quotes.quote_id) as num_quote_rows,
        quotes.tcv_usd / num_quote_rows as tcv_usd,
        approval_workflows.dealhub_workflow_step,

        -- Booleans
        quotes.is_syncing,
        quotes.is_superseding,
        quotes.has_custom_tc,

        -- Dates
        quotes.quote_start_date,
        quotes.quote_end_date,

        -- Timestamps
        quotes.quote_created_at,
        quotes.quote_approval_started_at,
        quotes.quote_last_modified_at,
        approval_workflows.dealhub_workflow_created_at,
        approval_workflows.dealhub_workflow_status_changed_at,
        iff(
            approval_workflows.dealhub_workflow_status_changed_at < quotes.quote_created_at, quotes.quote_created_at,
            approval_workflows.dealhub_workflow_status_changed_at
        ) as workflow_decision_at,
        min(workflow_decision_at) over (partition by quotes.quote_id) as first_manual_decision_at,
        max(workflow_decision_at) over (partition by quotes.quote_id) as final_manual_decision_at
    from
        quotes
        left join approval_workflows
            on quotes.quote_id = approval_workflows.quote_id
),

final as (
    select
        * exclude num_quote_rows,
        dealhub_workflow_id is not null as has_approval_workflow,
        coalesce(datediff('seconds', first_manual_decision_at, final_manual_decision_at) < 60, false) as has_automated_workflow
    from quotes_approvals
)

select * from final
