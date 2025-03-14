-- stg_google_sheets_deel__centralized_payroll_reporting_ops_control.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        "_ROW" as submission_id,

        -- Strings
        assigned_prms as assigned_prms_slack_id,
        country as country_name,
        weekly_highlights_ as weekly_highlights,
        weekly_lowlights,
        brief_summary as brief_summary_of_the_risk_root_cause,


        -- Numbers
        tickets_resolved as zd_total_tickets_resolved,
        _frt as zd_frt_pct,
        _nrt as zd_nrt_pct,
        _tpt_solved_within_24_h as zd_tpt_solved_within_24hs_pct,
        _tickets_with_csat_4 as zd_tickets_with_csat_higher_than_4_pct,
        odp_eor as odp_total_number_of_eor,
        odp_gp as odp_total_number_of_gp,
        eor_ees_prm as total_number_of_eor_ees_handled_per_prm,
        gp_ees_prm as total_number_of_gp_ees_handled_per_prm,
        number_of_risk_events as total_number_of_risk_events,


        -- Booleans


        -- Dates


        -- Timestamps
        try_to_date(week_date) - interval '1 week' as submission_week,
        case
            when try_to_timestamp(timestamp, 'MM/DD/YYYY') is not null then try_to_timestamp(timestamp, 'MM/DD/YYYY')
            when try_to_timestamp(timestamp, 'MON DD, YYYY, HH:MI:SS AM') is not null then try_to_timestamp(timestamp, 'MON DD, YYYY, HH:MI:SS AM')
            else try_to_timestamp(timestamp) -- fallback for other formats
        end as reporting_created_at,
        _fivetran_synced


    from
        {{ source('google_sheets', 'centralized_payroll_reporting_ops_control') }}
)

select * from final
