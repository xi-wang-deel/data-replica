-- rpt_payslip_quality

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'payslip_id',
    tags = ['bi_daily']
) }}

with upload_due_date as (
    select
        task_template_id,
        payroll_event_id,
        task_due_at,
        task_name
    from {{ ref('fact_pcc_tasks') }}
    where task_template_id = 12
),

ops as (
    select
        t.task_id,
        t.name as task_name,
        t.source_type,
        t.status,
        t.country,
        t.created_at,
        t.due_at,
        t.completed_at,
        f.custom_value as contract_oid

    from {{ ref('fact_ops_workbench_tasks') }} as t
        left join {{ ref('fact_ops_workbench_custom_fields') }} as f
            on t.task_id = f.task_id
    where
        t.source_type = 'PAYROLL_CHANGES_RECORDS'
        and f.custom_field_name in ('OID')
),

join_ops as (

    select
        ps.payslip_id,
        ps.contract_oid,
        ps.cycle_start_date,
        ps.cycle_end_date,
        datediff(day, ps.cycle_end_date, o.created_at) as datediff_cycle_correction,
        row_number() over (partition by ps.contract_oid order by datediff_cycle_correction asc) as rank_datediff

    from {{ ref('fact_payslips') }} as ps
        inner join ops as o
            on
                ps.contract_oid = o.contract_oid
                and datediff(day, ps.cycle_end_date, o.created_at) >= 0
),

qa_agg as (
    select
        contract_oid,
        payroll_event_id,
        count(distinct flag_id) as count_flag,
        listagg(flag_description, ' ,') as flag_description
    from {{ ref('payroll_qa_flags') }}
    group by 1, 2
),

liabilities as (
    select
        pp.payroll_event_external_id as payroll_event_id,
        pp.upload_status as liability_upload_status,
        pp.created_at as liability_created_at,
        pp.uploaded_at as liability_uploaded_at,
        row_number() over (partition by pp.payroll_event_external_id order by pp.created_at desc nulls last) as rn
    from {{ ref('payroll_packages') }} as pp
    where pp.package_type in ('liabilities', 'liabilityPayments')
),

payment_requests as (
    select *
    from {{ ref('fact_payment_requests') }}
    where status != 'CANCELLED'
    -- some payslips have 2 successful payment request (even when they requesed just one) TODO: find out why this is the case.
    qualify row_number() over (partition by payroll_event_id order by request_id) = 1
),

ps as (
    select distinct
        -- IDs    
        s.payslip_id,
        ps.contract_oid,
        s.payroll_package_id,
        s.payroll_event_external_id as payroll_event_id,
        ps.employee_profile_id,
        ps.rejected_by_user_id,
        ps.uploader_user_id,
        ps.publisher_user_id,

        -- Strings
        ps.publisher_user_email,
        ps.payroll_event_type,
        ps.payslip_status,
        ps.rejected_reason,
        ps.contract_type_main,
        datediff(day, coalesce(ps.payslip_uploaded_at, current_date()), dd.task_due_at) as datediff_upload_payslip,
        q.cycle_quality,
        q.cycle_start_date,
        q.cycle_end_date,
        qa_agg.flag_description,
        case
            when datediff(day, coalesce(ps.payslip_uploaded_at, current_date()), dd.task_due_at) < 0 then 'late'
            when dd.task_due_at is null then 'no_calendar'
            else 'on-time'
        end as upload_status,
        ps.payslip_publishing_status,
        case
            when pc.expected_pay_date is null then 'missing_calendar'
            when coalesce(pr.request_completed_at, l.liability_created_at) is null then 'missing_payment_timestamp'
            when
                date_trunc(day, coalesce(pr.request_completed_at, l.liability_created_at)) <= date_trunc(day, pc.expected_pay_date)
                then 'paid_on_time'
            else 'paid_late'
        end
            as payment_status,

        --Booleans
        coalesce(coalesce(qa_agg.count_flag, 0) > 0, false)
            as has_qa_flag,
        coalesce(s.payslip_deleted_at is not null, false) as is_deleted,
        coalesce(s.payslip_updated_at > s.payslip_published_at, false) as adjusted_after_published,
        case  --noqa
           when  --noqa
               date_trunc(day, coalesce(pr.request_completed_at, l.liability_created_at)) <= date_trunc(day, pc.expected_pay_date)  --noqa
               and ps.payslip_publishing_status in ('on_time','early')  --noqa
            --    and datediff(day, coalesce(ps.uploaded_at, current_date()), dd.task_due_at) <= 0  --noqa
               and coalesce (qa_agg.count_flag, 0) = 0 --noqa
               then true  --noqa
           else false  --noqa
        end as was_payslip_perfect, --noqa

        -- Timestamps
        ps.payslip_uploaded_at,
        ps.payslip_published_at,
        s.payslip_deleted_at,
        dd.task_due_at as upload_due_at,
        coalesce(pr.request_completed_at, l.liability_created_at) as paid_at,
        pc.expected_pay_date,

        -- Numeric
        coalesce(qa_agg.count_flag, 0) as count_flag,
        coalesce(o.datediff_cycle_correction is not null, false) as was_payslip_adjusted

    from {{ ref('stg_deel_public__payslips') }} as s
        left join {{ ref('fact_payslips') }} as ps
            on s.payslip_id = ps.payslip_id
        left join upload_due_date as dd
            on s.payroll_event_external_id = dd.payroll_event_id
        left join qa_agg
            on
                ps.payroll_event_external_id = qa_agg.payroll_event_id
                and ps.contract_oid = qa_agg.contract_oid
        left join payment_requests as pr
            on
                ps.payroll_event_external_id = pr.payroll_event_id
                and ps.contract_oid = pr.method_client_ref
        left join liabilities as l
            on
                ps.payroll_event_external_id = l.payroll_event_id
                and l.rn = 1
        inner join {{ ref('rpt_payroll_cycle_quality_framework') }} as q
            on s.payroll_event_external_id = q.payroll_event_id
        left join {{ ref('fact_payroll_cycles') }} as pc
            on q.payroll_event_id = pc.payroll_event_id
        left join {{ ref('dim_legal_entity') }} as e
            on q.payroll_legal_entity_id = e.legal_entity_id
        left join join_ops as o
            on
                ps.payslip_id = o.payslip_id
                and o.rank_datediff = 1
    where q.experience_type = 'GP'
)

select * from ps
