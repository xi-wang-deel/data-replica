-- int_monday_onboarding_board.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['bi_daily']
  )
}}

{% set column_name_map = {
    'Board ID': 'board_plan_id',
    'Company Admin Link': 'company_admin_link',
    'Company CSM Client Segment': 'company_client_csm_segment',
    'Company Name': 'company_name',
    'Company Organization ID': 'company_organization_id',
    'Company Region': 'company_region',
    'Created Date': 'created_at',
    'Description': 'description',
    'GSID': 'gsid',
    'Last updated': 'last_updated_at',
    'Lead PIM': 'lead_pim',
    'Manager Name': 'manager_name',
    'Migration Batch': 'migration_batch',
    'Monday.Com Board': 'monday_com_board',
    'OBM': 'obm',
    'OBM Pulse' : 'obm_pulse',
    "OBM's Manager": 'obm_manager',
    'Owner': 'owner',
    'Owner Manager Name': 'owner_manager_name',
    "Owner's Manager": 'owner_manager',
    'PIM': 'pim',
    "PIM's Manager": 'pim_manager',
    'PRM': 'prm',
    'Payroll Implementation Manager Name': 'payroll_implementation_manager_name',
    'Segment': 'segment',
    'Status Name': 'status_name',
    'Subitems': 'subitems',
    'Workspace ID': 'workspace_id'
} %}

{% set milestone_name_map = {
    'Kick-off Status':'kick_off_status', 
    'Payroll Activation Status':'payroll_activation_status', 
    'Discovery Call Status':'discovery_cmilestone_status', 
    'EE Onboarding Status':'ee_onboarding_status',
    'Document Submission Status':'document_submission_status', 
    'Deel Training Status':'deel_training_status', 
    'Internal Handover Status':'internal_handover_status', 
    'PIM: First Payroll Status':'pim_first_payroll_status',
    'Set Up Initial Recurring Benefit Deductions':'benefit_deductions_status',
    'YTD / Parellel run Data Status / CHECK / YES / DUPLICATIVE WITH Client sign-off on Deel YTD':'ytd_parallel_status',
    'POA/ TPAS and Employer set up':'poa_tpas_employer_set_up_status',
    'Deposit payment status':'deposit_payment_status'
} %}

with items as (
    select *
    from {{ ref('stg_monday__item') }}
),

column_values as (
    select *
    from {{ ref('stg_monday__column_value') }}
),

onboarding_column_values as (
    select
        items.board_id,
        items.item_id,
        {{ dbt_utils.generate_surrogate_key(['items.board_id', 'items.item_id']) }} as unique_key,
        items.item_name as plan_name,
        -- Loop through each key-value pair in the `column_name_map` dictionary defined on top.
        -- `column_title` is the key (e.g., specific title of a custom column in a Monday board), `column_name` is the alias of the final column.
        {% for column_title, column_name in column_name_map.items() %}
            -- Selects the maximum value of `cv.column_text` where the `cv.column_title` matches the current `column_title`
            max(
                case
                    when cv.column_title = {{ column_title | tojson | replace('"', "'") }} then cv.column_text
                end
            ) as {{ column_name }}{% if not loop.last %},{% endif %}
        {% endfor %}
    from items
        left join column_values as cv
            on
                items.board_id = cv.board_id
                and items.item_id = cv.item_id
    -- onboarding board id 
    where
        items.board_id = '1726473154'
        and items._fivetran_deleted = false
    group by 1, 2, 3, 4
),

milestone_status as (
    select
        items.board_id,
        items.item_id,
        items.item_name as plan_name,
        max(
            case when column_values.column_title = 'Status' then column_values.column_text end
        ) as status,
        max(
            case when column_values.column_title = 'Milestone Tracking' then column_values.column_text end
        ) as milestone_tracking
    from items
        left join column_values
            on
                items.board_id = column_values.board_id
                and items.item_id = column_values.item_id
    group by 1, 2, 3
),

milestone_gs_mapping as (
    select
        milestone_status.board_id,
        milestone_status.plan_name,
        milestone_status.milestone_tracking,
        coalesce(monday_status_mapping.gainsight_value, milestone_status.status) as status
    from milestone_status
        left join {{ ref('monday_status_mapping') }}
            on
                milestone_status.milestone_tracking = monday_status_mapping.milestone_tracking
                and milestone_status.status = monday_status_mapping.monday_value
),

final as (
    select
        ocv.*,
        -- Loop through each key-value pair in the `milestone_name_map` dictionary defined on top.
        -- `milestone` is the key (e.g., the name of a milestone), `column_name` is the value (e.g., the alias for the column)
        {% for milestone, column_name in milestone_name_map.items() %}
            -- Selects the maximum `status` value for each milestone where the milestone_tracking matches the current milestone.
            max(
                case
                    when milestone_gs_mapping.milestone_tracking = '{{ milestone }}' then milestone_gs_mapping.status
                end
            ) as {{ column_name }}{% if not loop.last %},{% endif %}
        {% endfor %}
    from onboarding_column_values as ocv
        left join milestone_gs_mapping
            on ocv.board_plan_id = milestone_gs_mapping.board_id
    group by all
)

select
    -- ids
    unique_key,
    board_plan_id,
    workspace_id,
    gsid,
    company_organization_id,
    -- strings
    plan_name,
    company_admin_link,
    company_client_csm_segment,
    company_name,
    company_region,
    description,
    lead_pim,
    pim_manager,
    pim,
    manager_name,
    obm,
    obm_pulse,
    obm_manager,
    owner,
    owner_manager_name,
    owner_manager,
    prm,
    payroll_implementation_manager_name,
    segment,
    status_name,
    subitems,
    monday_com_board,
    migration_batch,
    -- milestone status
    kick_off_status,
    payroll_activation_status,
    discovery_cmilestone_status,
    ee_onboarding_status,
    document_submission_status,
    deel_training_status,
    internal_handover_status,
    pim_first_payroll_status,
    benefit_deductions_status,
    ytd_parallel_status,
    poa_tpas_employer_set_up_status,
    deposit_payment_status,
    -- timestamps
    created_at,
    to_timestamp(replace(last_updated_at, 'UTC', '+00:00')) as last_updated_at
from final
