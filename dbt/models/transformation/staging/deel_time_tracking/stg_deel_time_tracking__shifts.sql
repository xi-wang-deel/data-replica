-- stg_deel_time_tracking__shifts.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_time_tracking',
    tags = ['hourly']
  )
}}

with final as (
	            select
		            -- IDs
                    id as shift_id,
                    public_id,
                    time_sheet_id,
		            -- Strings
                    created_by as shift_created_by,
                    description as shift_description,
                    status as time_sheet_status,
                    shift_type,
		            -- Numerics
                    total_hours as shift_total_hours,
                    total_break as shift_total_break,
                    total_worked_hours as shift_worked_hours,
		            -- Booleans
		            -- Dates
                    approval_due_date as shift_approval_due_date,
		            -- Timestamps
                    "START" as shift_start_at,
                    "END" as shift_end_at,
                    created_at as shift_created_at,
                    updated_at as shift_last_update_at
		            -- Semi-structured data
		        from
		            {{ source('deel_time_tracking', 'shifts') }}
                where _fivetran_deleted = false
    )

select *
from final


