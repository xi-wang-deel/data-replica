-- int_eor_amendment_statuses.sql

{{
  config(
    materialized = 'table',
    unique_key = 'status_id',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

-- Preliminary steps:
--  - Extract level in the status "hierarchy"
--  - Extract isolated name of the parent status
--  - Change all mentions of "Init" to "Initialized" for readability
with prepare_parent_statuses as (

    select
        *,
        regexp_count(name, '\\.') + 1 as status_hierarchy,
        array_slice(split(name, '.'), -2, -1)[0]::string as parent_status,
        regexp_replace(friendly_name, 'Init', 'Initialized') as friendly_name_init_cleaned
    from {{ ref('stg_deel_eor_experience__amendment_statuses') }}

),

-- Prepare prefixes, names, and suffixes for descriptive friendly status naming
prepare_string_components as (

    select
        *,
        case -- Make prefix descriptive of current document/step
            when parent_status in ('EA', 'SOW') then parent_status
            when parent_status = 'CustomReview' then 'Custom Review'
            when parent_status = 'LegalReview' then 'Legal Review'
            else ''
        end as status_prefix,
        case -- Remove redundancies when mentioning EA, SOW, or Custom Review in parent and main statuses
            when parent_status = 'CustomReview' and friendly_name = 'Custom review' then ''
            when parent_status in ('EA', 'SOW', 'CustomReview')
                then regexp_replace(
                    friendly_name_init_cleaned, '(ea | ea|sow | sow|custom | custom)', '',
                    1, 0, 'i'
                )
            when friendly_name = 'Preparing done' then 'Preparing Documents Done'
            else friendly_name_init_cleaned
        end as status_main_name,
        case -- Add suffix for statuses awaiting HRX action
            when name like '%WaitingHRXAction%' then '(Waiting HRX Action)'
            else ''
        end as status_suffix
    from prepare_parent_statuses

),

-- Concatenate prefix, name, and suffix for each friendly status name
concatenate_friendly_names as (

    select
        *,
        trim(concat_ws(' ', status_prefix, status_main_name, status_suffix)) as friendly_name_concat
    from prepare_string_components

),

-- Capitalize mentions of EA, SOW, and HRX
capitalize_document_names as (

    select
        *,
        regexp_replace(
            regexp_replace(
                regexp_replace(
                    initcap(friendly_name_concat), 'Ea', 'EA'
                ),
                'Sow', 'SOW'
            ),
            'Hrx', 'HRX')
            as friendly_name_clean
    from concatenate_friendly_names
),

-- Handle specific cases of status and parent status friendly names
final as (
    select
        status_id,
        parent_id,
        name,
        friendly_name,
        case -- Specify when EA/SOW is awaiting signature
            when
                friendly_name_clean = 'EA Initialized'
                and name like '%AwaitingSignature%' then 'EA Initialized for Signature'
            when
                friendly_name_clean = 'SOW Initialized'
                and name like '%AwaitingSignature%' then 'SOW Initialized for Signature'
            when
                friendly_name_clean = 'EA Skipped'
                and name like '%AwaitingSignature%' then 'EA Signature Skipped'
            when
                friendly_name_clean = 'SOW Skipped'
                and name like '%AwaitingSignature%' then 'SOW Signature Skipped'
            else friendly_name_clean
        end as friendly_name_clean,
        case -- Clean parent status naming for "Preparing Documents" and "Awaiting Signature" statuses
            when name like 'PreparingDocuments.WaitingHRXAction%' then 'Preparing Documents - Waiting HRX Action'
            when name like 'PreparingDocuments.LegalReview%' then 'Preparing Documents - Legal Review'
            when name like 'PreparingDocuments.AmendmentRequested%' then 'Preparing Documents - Amendment Requested'
            when name like 'AwaitingSignature%' then 'Awaiting Signature'
            else name
        end as parent_friendly_name_clean,
        case -- Match naming on Admin Platform. NULL if not applicable.
            when name like 'PreparingDocuments.WaitingHRXAction%' then 'Preparing Documents - Waiting HRX Action'
            when name like 'PreparingDocuments.LegalReview%' then 'Preparing Documents - Legal Review'
            when name like 'PreparingDocuments.AmendmentRequested%' then 'Preparing Documents - Amendment Requested'
            when name like 'AwaitingSignature%' and name like '%Pending%' then 'Awaiting Signature - ' || friendly_name
            when name in ('Active', 'Cancelled', 'Upcoming', 'Rejected', 'Void') then name
        end as admin_platform_name,
        status_hierarchy,
        client_status,
        admin_index,
        show_admin_filter,
        is_actionable_queue
    from capitalize_document_names

)

select *
from final
