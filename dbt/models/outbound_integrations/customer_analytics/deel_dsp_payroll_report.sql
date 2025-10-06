-- deel_dsp_payroll_report.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'customer_analytics',
    tags = ['daily']
) }}

with dsp_report_base as (
    select *
    from {{ ref('amazon_dsp_report_base') }}
),

g2nsnp as (
    select *
    from {{ ref('stg_deel_public__g2n_report_mapping_snapshots') }}
    where unit_of_measure = 'CURRENCY'
),

g2n_items as (
    select
        g2n_report_id,
        g2n_report_item_id,
        contract_id,
        data
    from {{ ref('stg_deel_public__g2n_report_items') }}
),

payroll_data as (
    select
        snp.g2n_report_mapping_id,
        snp.g2n_report_id,
        gri.contract_id,
        c.contract_oid,
        snp.sub_category_name as paycode_type,
        snp.label as title,
        iff(try_cast(gri.data[snp.label]::string as float) is not null, gri.data[snp.label]::float, 0) as total

    from g2nsnp as snp
        inner join g2n_items as gri
            on snp.g2n_report_id = gri.g2n_report_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on gri.contract_id = c.contract_id
    where total > 0
),

final as (
    select
        drb.dsp_country,
        drb.company_name,
        drb.business_unit_code,
        drb.dsp_short_code,
        drb.delivery_station,
        drb.contract_id,
        drb.transporter_id,
        drb.legal_last_name,
        drb.legal_first_name,
        drb.job_title,
        drb.city,
        drb.start_date,
        drb.years_of_service,
        drb.position_status,
        drb.termination_end_date,

        fep.cycle_type as pay_frequency,
        drb.compensation_scale,

        date_part(year, wp.cycle_start_date) as year,
        concat(wp.cycle_start_date, ' - ', wp.cycle_end_date) as pay_period,
        wp.payroll_event_type as payroll_type,
        wp.cycle_start_date,
        wp.cycle_end_date,
        wp.pay_date,
        pd.paycode_type,
        pd.title,
        pd.total

    from dsp_report_base as drb
        left join {{ source('ddd_payroll', 'fact_worker_payslips_source') }} as wp
            on
                drb.contract_id = wp.contract_id
                and wp.payslip_status = 'published'
        left join {{ source('ddd_payroll', 'fact_entity_payroll_cycles_source') }} as fep
            on wp.payroll_event_external_id = fep.payroll_event_id
        inner join payroll_data as pd
            on
                drb.contract_id = pd.contract_oid
                and fep.g2n_report_id = pd.g2n_report_id
)

select *
from final
order by contract_id
