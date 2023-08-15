-- fact_payslips.sql

{{ config(
    materialized = 'table',
    unique_key = 'payslip_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core_payroll',
    tags = ['hourly']
) }}

with last_published as (
    select
        eor_contract_id,
        global_payroll_contract_id,
        max(date_trunc(day, uploaded_at)) as last_published_payslip_uploaded_date
    from
    {{ ref('stg_deel_public__payslips') }}
    where
        (eor_contract_id is not null
            or global_payroll_contract_id is not null)
        and status = 'PUBLISHED'
    group by 1,2
),

payroll_packages as (
    select
        payroll_package_id,
        uploader_id
    from
    {{ ref('stg_deel_public__payroll_packages') }}
),

employment as (
    select
        contract_oid,
        eor_contract_id,
        gp_contract_id
    from
    {{ ref('stg_deel_employment__employments') }}
),

final as (
    select
        -- IDs
        eps.payslip_id,
        coalesce(ee_eor.contract_oid,ee_gp.contract_oid) as contract_oid,
        eps.payroll_package_id,
        eps.eor_contract_id,
        eps.global_payroll_contract_id,
        eps.employee_profile_id,
        eps.rejected_by_user_id,
        eps.uploader_user_id,
        eps.global_payroll_details_id,
        pp.uploader_id,

        -- Strings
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
        end as payslip_type,

        -- Numerics
        eps.published_by,

        -- Booleans
        iff(row_number() over (partition by eps.eor_contract_id order by eps.created_at desc) = 1, true, false) as is_most_recent,
        iff(pp.uploader_id = '-100', true, false) as is_api_integration,


        -- Dates
        eps.from_date as cycle_start,
        iff(eps.to_date is null, dateadd(day, -1, add_months(date_trunc(month, eps.from_date), 1)), eps.to_date) as cycle_end,

        -- Timestamps
        eps.published_at,
        eps.created_at,
        eps.updated_at,
        eps.deleted_at,
        eps.rejected_at,
        eps.uploaded_at,
        coalesce(lp_eor.last_published_payslip_uploaded_date, lp_gp.last_published_payslip_uploaded_date) as last_published_payslip_uploaded_at

    from
        {{ ref('stg_deel_public__payslips') }} eps
        left join last_published lp_eor
            on lp_eor.eor_contract_id = eps.eor_contract_id
        left join last_published lp_gp
            on lp_gp.global_payroll_contract_id = eps.global_payroll_contract_id
        left join payroll_packages as pp
            on pp.payroll_package_id = eps.payroll_package_id
        left join employment as ee_eor
            on ee_eor.eor_contract_id = eps.eor_contract_id
        left join employment as ee_gp
             on ee_gp.gp_contract_id = eps.global_payroll_contract_id
    where
        eps.eor_contract_id is not null
        or eps.global_payroll_contract_id is not null
)

select *
from final
