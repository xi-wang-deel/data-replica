-- stg_deel_time_tracking__time_sheets.sql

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
                    id as time_sheet_internal_id,
                    public_id as time_sheet_external_id,
                    contract_id as contract_oid,
	            	-- Strings
                    status as time_sheet_status,
                    created_by as time_sheet_created_by,
	            	-- Numerics
                    total_hours as time_sheet_total_hours,
                    total_break as time_sheet_total_break,
                    total_worked_hours as time_sheet_total_worked_hours,
	            	-- Booleans
	            	-- Dates
                    "DAY" as time_sheet_day,
	            	-- Timestamps
                     created_at as time_sheet_created_at,
                     updated_at as time_sheet_last_update_at
	            	-- Semi-structured data
	            from
	                {{ source('deel_time_tracking', 'time_sheets') }}
                where _fivetran_deleted = false
)

select *
from final


