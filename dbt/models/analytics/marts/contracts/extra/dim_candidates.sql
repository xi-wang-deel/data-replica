-- dim_candidates.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['daily'],
) }}

with final as (
    select
        -- IDs
        c.candidate_id,
        c.public_id,
        c.talent_id,
        c.vendor_requisition_id,
        c.approval_request_id,
        c.contract_id,
        c.created_by_id,
        c.updated_by_id,

        -- Strings
        c.first_name,
        c.last_name,
        c.email,
        c.job_title,
        c.candidate_status,
        c.residence_country,
        c.open_to_work_countries,
        c.right_to_work_countries,
        c.avatar_url,
        c.linkedin_url,
        c.portfolio_url,
        c.note,
        c.currency,
        c.rate_scale,
        contracts.contract_type_group,
        contracts.contract_type_main,

        -- Numerics
        c.rate,
        c.yoe,

        -- Dates 
        contracts.start_date as contract_start_date,
        contracts.end_date as contract_end_date,

        -- Timestamps
        contracts.created_at as contract_created_at,
        contracts.activated_at as contract_activated_at,
        contracts.deactivated_at as contract_deactivated_at,
        c.rejected_at,
        c.approved_at,
        co.approved_at as candidate_offer_approved_at,
        co.rejected_at as candidate_offer_rejected_at,
        greatest_ignore_nulls(c.approved_at, co.approved_at) as candidate_approved_by_both_parties_at,
        c.status_updated_at,
        c.created_at,
        c.updated_at

    from {{ ref('stg_deel_vms__candidates') }} as c
        left join {{ ref('stg_deel_vms__candidate_offers') }} as co
            on c.candidate_id = co.candidate_id
        left join {{ ref('int_contracts') }} as contracts
            on c.contract_id = contracts.contract_id

)

select *
from final
