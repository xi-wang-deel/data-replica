-- shield_au_taxes_hourly_reports.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'shield',
    tags = ['daily']
  )
}}

with final as (
    select
        s.shield_au_tax_id,
        s.hourly_report_id,
        s.prt_amount,
        s.super_amount,

        -- Hourly report
        coalesce(sum(hr_contractor.total), 0) as total_contractor_payment,
        coalesce(sum(case when hr_contractor.type in ('offcycle', 'other') then hr_contractor.total else 0 end), 0) as other,
        coalesce(sum(case when hr_contractor.type in ('work', 'task', 'pro_rata', 'milestone') then hr_contractor.total else 0 end), 0) as work,
        coalesce(sum(case when hr_contractor.type = 'expense' then hr_contractor.total else 0 end), 0) as expenses,
        coalesce(sum(case when hr_contractor.type = 'bonus' then hr_contractor.total else 0 end), 0) as bonuses,
        coalesce(sum(case when hr_contractor.type = 'commission' then hr_contractor.total else 0 end), 0) as commissions,
        coalesce(sum(case when hr_contractor.type = 'deduction' then hr_contractor.total else 0 end), 0) as deduction,
        coalesce(sum(case when hr_contractor.type = 'overtime' then hr_contractor.total else 0 end), 0) as overtime,
        coalesce(sum(case when hr_contractor.type = 'vat' then hr_contractor.total else 0 end), 0) as vat,
        s.created_at,
        s.updated_at
    from {{ ref('stg_deel_public__shield_au_taxes') }} as s
        left join {{ ref('stg_deel_public__hourly_report') }} as hr
            on s.hourly_report_id = hr.hourly_report_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on hr.shield_source_contract_id = c.contract_id
        left join {{ ref('stg_deel_public__hourly_report') }} as hr_contractor
            on hr.shield_source_invoice_id = hr_contractor.invoice_id
    where hr_contractor.status in ('approved', 'paid')
    group by all

)

select *
from final
