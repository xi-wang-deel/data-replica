-- fact_payslips.sql

{{ config(
    materialized = 'table',
    unique_key = 'payslip_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core_payroll',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
) }}

with payslips as (
    select *
    from {{ ref('stg_deel_public__payslips') }}
),

payslip_calendar as (
    select
        payslips.payslip_id,
        payslips.published_at,
        pc.payslips_published_date as expected_payslips_published_date
    from payslips
        left join {{ ref('stg_deel_employment__payroll_events') }} as pe
            on payslips.payroll_event_external_id = pe.payroll_event_id
        left join {{ ref('stg_deel_employment__payroll_calendar') }} as pc
            on pe.payroll_calendar_id = pc.payroll_calendar_id
),

calendar_comparison as (
    select
        payslip_id,
        expected_payslips_published_date,
        datediff(day, published_at, expected_payslips_published_date) as payslip_publishing_datediff,
        datediff(day, current_date(), expected_payslips_published_date) as days_till_expected_payslip_publishing
    from payslip_calendar
),

last_published as (
    select
        coalesce(eor_contract_id, global_payroll_contract_id, peo_contract_id, hris_contract_id) as contract_id,
        max(uploaded_at) as last_published_payslip_uploaded_at
    from payslips
    where
        (
            eor_contract_id is not null
            or global_payroll_contract_id is not null
            or peo_contract_id is not null
            or hris_contract_id is not null
        )
        and status = 'published'
    group by 1
),

payslip_approval as (
    select
        payslip_id,
        max(case when approver_user_id < 0 then created_at end) as bot_approved_at,
        max(case when approver_user_id > 0 then created_at end) as manual_approved_at
    from {{ ref('stg_deel_public__payslip_approvals') }}
    group by 1
),

payroll_packages as (
    select
        payroll_package_id,
        uploader_id
    from {{ ref('int_payroll_package_enriched') }}
),

employment as (
    select
        contract_oid,
        eor_contract_id,
        gp_contract_id
    from {{ ref('stg_deel_employment__employments') }}
),

final as (
    select
        -- IDs
        eps.payslip_id,
        coalesce(ee_eor.contract_oid, ee_gp.contract_oid) as contract_oid,
        eps.payroll_package_id,
        eps.payroll_event_external_id,
        eps.eor_contract_id,
        eps.global_payroll_contract_id,
        eps.peo_contract_id,
        eps.hris_contract_id,
        eps.employee_profile_id,
        eps.rejected_by_user_id,
        eps.uploader_user_id,
        eps.global_payroll_details_id,
        pp.uploader_id,

        -- Strings
        eps.payroll_event_external_type,
        eps.filename,
        eps.status,
        eps.rejected_reason,

        case
            when datediff('day', eps.created_at, current_date()) > 30 then ' 30 days +'
            else to_char(eps.created_at, 'yyyy-mm-dd')
        end as created_date_category,

        case
            when eps.eor_contract_id is not null then 'EOR'
            when eps.global_payroll_contract_id is not null then 'Global Payroll'
            when eps.peo_contract_id is not null then 'PEO'
            when eps.hris_contract_id is not null then 'HRIS'
        end as payslip_type,

        case
            when calendar_comparison.expected_payslips_published_date is null
                then 'missing_calendar'
            when eps.published_at is null
                then
                    case
                        when calendar_comparison.days_till_expected_payslip_publishing = 0
                            then 'due_today'
                        when calendar_comparison.days_till_expected_payslip_publishing < 0
                            then 'overdue'
                        when calendar_comparison.days_till_expected_payslip_publishing > 0
                            then 'due_later'
                    end
            when calendar_comparison.payslip_publishing_datediff = 0
                then 'on_time'
            when calendar_comparison.payslip_publishing_datediff > 0
                then 'early'
            when calendar_comparison.payslip_publishing_datediff < 0
                then 'late'
        end as payslip_publishing_status,

        -- Numerics
        eps.published_by,
        calendar_comparison.payslip_publishing_datediff,
        calendar_comparison.days_till_expected_payslip_publishing,

        -- Booleans
        iff(row_number() over (partition by eps.eor_contract_id order by eps.created_at desc) = 1, true, false) as is_most_recent,
        iff(pp.uploader_id = '-100', true, false) as is_api_integration,


        -- Dates
        eps.from_date as cycle_start,
        iff(eps.to_date is null, dateadd(day, -1, add_months(date_trunc(month, eps.from_date), 1)), eps.to_date) as cycle_end,

        -- Timestamps
        eps.created_at,
        eps.published_at,
        eps.updated_at,
        eps.deleted_at,
        eps.rejected_at,
        eps.uploaded_at,
        pa.bot_approved_at,
        pa.manual_approved_at,
        coalesce(
            lp_eor.last_published_payslip_uploaded_at,
            lp_gp.last_published_payslip_uploaded_at,
            lp_peo.last_published_payslip_uploaded_at,
            lp_hris.last_published_payslip_uploaded_at
        ) as last_published_payslip_uploaded_at,
        calendar_comparison.expected_payslips_published_date

    from payslips as eps
        left join last_published as lp_eor
            on eps.eor_contract_id = lp_eor.contract_id
        left join last_published as lp_gp
            on eps.global_payroll_contract_id = lp_gp.contract_id
        left join last_published as lp_peo
            on eps.peo_contract_id = lp_peo.contract_id
        left join last_published as lp_hris
            on eps.hris_contract_id = lp_hris.contract_id
        left join payroll_packages as pp
            on eps.payroll_package_id = pp.payroll_package_id
        left join employment as ee_eor
            on eps.eor_contract_id = ee_eor.eor_contract_id
        left join employment as ee_gp
            on eps.global_payroll_contract_id = ee_gp.gp_contract_id
        left join payslip_approval as pa
            on eps.payslip_id = pa.payslip_id
        left join calendar_comparison
            on eps.payslip_id = calendar_comparison.payslip_id
)

select *
from final
