-- stg_deel_public__eor_time_offs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly'],
    enabled = False
  )
}}

with final as (
    select
        id as eor_time_off_id,
        eor_contract_id,
        contract_id,
        requester_id as requester_profile_id,
        reviewer_id as reviewer_profile_id,
        start_date,
        end_date,
        status,
        type,
        description,
        days_used_start_year,
        days_used_end_year,
        reason,
        denial_reason,
        is_start_date_half_day,
        is_end_date_half_day,
        requested_at,
        requester,
        reviewed_at,
        reviewer,
        days_used,
        created_at,
        updated_at,
        deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from
        {{ source('deel_public', 'eor_time_offs') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
