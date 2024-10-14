-- rpt_payroll_quality_by_contract.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    unique_key = 'unique_key',
    tags = ['bi_daily']
) }}

with g2n_by_cycle as (
    select
        g.payroll_event_external_id as payroll_event_id,
        count(g.g2n_report_id) as count_g2n,
        count(case when g.g2n_deleted_at is not null then g.g2n_report_id end) as count_deleted_g2n,
        count(case when g.g2n_created_at > p.first_payroll_published_at then g.g2n_report_id end) as count_g2n_after_payroll_published
    from {{ ref('int_g2n_reports') }} as g
        left join {{ ref('fact_payroll_cycles') }} as p
            on g.payroll_event_external_id = p.payroll_event_id
    group by g.payroll_event_external_id
),

-- Payroll Rejection Metrics 
payroll_rejected_events as (
    select
        e.payroll_event_id,
        e.version,
        e.status,
        e.rejected_by,
        e.rejected_at,
        p.name,
        p.email,
        ide.job_title,
        coalesce(p.email ilike '%deel.com%', false) as was_rejected_by_deel
    from {{ ref('stg_deel_employment__payroll_event_versions') }} as e
        left join {{ ref('stg_deel_public__profile') }} as p
            on e.rejected_by = p.user_id
        left join {{ ref('int_deel_employees') }} as ide
            on p.profile_id = ide.deel_profile_id
    where e.status = 'REJECTED'
),

rejection_metrics as (
    select
        payroll_event_id,
        count(distinct version) as count_rejection,
        count(distinct case when was_rejected_by_deel = false then version end) as count_rejected_by_client,
        max(rejected_at) as last_rejected_at,
        listagg(distinct name, ', ') as rejected_by_name,
        listagg(distinct job_title, ', ') as rejected_by_job_title
    from payroll_rejected_events
    group by payroll_event_id
),

-- Adjusted Payroll Report Item logic - CTE 1
count_items_changed as ( -- count of payroll items that were changed
    select
        employment_payroll_event_id,
        max(updated_at) as last_updated_at,
        count(distinct payroll_report_item_id) as count_updated_items
    from {{ ref('stg_deel_employment__payroll_report_items') }}
    where last_change_by is not null
    group by employment_payroll_event_id
),

items_by_payroll_event as ( -- getting number of updated items per contract id and payroll event id
    select
        pri.value as contract_oid,
        epe.payroll_event_id,
        max(count_items_changed.last_updated_at) as last_updated_at,
        sum(count_items_changed.count_updated_items) as items_adjusted_on_payroll_report
    from
        {{ ref('stg_deel_employment__employment_payroll_events') }} as epe
        left join {{ ref('stg_deel_employment__payroll_report_items') }} as pri
            on epe.employment_payroll_event_id = pri.employment_payroll_event_id
        left join count_items_changed
            on epe.employment_payroll_event_id = count_items_changed.employment_payroll_event_id
    where pri.value is not null
    group by pri.value, epe.payroll_event_id
),

adjustments_per_payslip as (
    select
        i.payroll_event_id,
        i.contract_oid,
        sum(case
            when coalesce(i.last_updated_at > fp.payslip_published_at, false) = true then 1
            else 0
        end) as count_payslips_with_items_adjusted_after_publishing_date,
        sum(i.items_adjusted_on_payroll_report) as count_items_adjusted_on_payroll_report
    from
        {{ ref('fact_payslips') }} as fp
        inner join items_by_payroll_event as i
            on
                fp.contract_oid = i.contract_oid
                and fp.payroll_event_external_id = i.payroll_event_id
    where
        i.last_updated_at is not null
        and coalesce(dateadd(day, 7, i.last_updated_at) > fp.expected_payslips_published_date, false) = true
    group by i.payroll_event_id, i.contract_oid
),

payslip_deleted as (
    select
        ps.payroll_event_external_id as payroll_event_id,
        c.contract_oid,
        count(case when ps.payslip_deleted_at is not null and ps.payslip_deleted_at > ps.payslip_published_at then ps.payslip_id end)
            as count_payslips_deleted_after_publishing

    from {{ ref('stg_deel_public__payslips') }} as ps
        left join {{ ref('int_contracts') }} as c
            on coalesce(ps.eor_contract_id, ps.global_payroll_contract_id, ps.peo_contract_id, ps.hris_contract_id) = c.contract_id
    group by
        ps.payroll_event_external_id,
        c.contract_oid
),

customers_contact as (
    select
        psm.payroll_event_id,
        c.contract_oid,
        count(distinct psm.payroll_support_request_message_id) as count_pcc_messages_per_contract,
        count(distinct case when rc.root_cause is not null then psm.payroll_support_request_message_id end)
            as error_pcc_messages_per_contract
    from
        {{ ref('payroll_support_messages') }} as psm
        left join {{ ref('zendesk_support_deel__tickets') }} as z
            on psm.zendesk_ticket_id = z.ticket_id
        left join {{ ref('payroll_quality_root_causes') }} as rc
            on z.last_chat_load_root_cause = rc.root_cause
        left join {{ ref('int_contracts') }} as c
            on psm.affected_employee_contract_id = c.contract_id
    where
        psm.payroll_step in ('PAYROLL_PACKAGE', 'PAYROLL_SUBMISSION')
        and psm.affected_employee_contract_id is not null
    group by psm.payroll_event_id, c.contract_oid
),


quality_join as (
    select
        pp.*,
        pc.expected_pay_date,
        pc.payroll_submission_status,
        pc.payroll_publishing_status,
        pc.payroll_approval_status,
        case
            when pp.last_payslip_published_at <= pp.expected_payslips_published_date then 'on_time'
            when pp.last_payslip_published_at > pp.expected_payslips_published_date then 'late'
            when pp.last_payslip_published_at is null then 'overdue'
            when pp.expected_payslips_published_date is null then 'missing_calendar'
        end as payslip_publishing_status,
        case
            when date_trunc(day, pp.last_request_payment_done_at) <= pc.expected_pay_date then 'on_time'
            when date_trunc(day, pp.last_request_payment_done_at) > pc.expected_pay_date then 'late'
            when pp.last_request_payment_done_at is null then 'missing_payment'
            when pc.expected_pay_date is null then 'missing_calendar'
        end as payment_request_status,
        coalesce(payslip_publishing_status = 'on_time', false) as has_payslip_published_ontime,
        coalesce(gc.count_g2n_after_payroll_published > 0, false) as has_g2n_generated_after_payroll_published,
        coalesce(
            coalesce(i.count_items_adjusted_on_payroll_report, 0) = 0
            and coalesce(pd.count_payslips_deleted_after_publishing, 0) = 0
            and coalesce(r.count_rejected_by_client > 0, false) = false,
            false
        ) as was_cycle_accurate,
        coalesce(r.count_rejection > 0, false) as was_rejected,
        coalesce(date_trunc(day, pp.last_request_payment_done_at) <= pc.expected_pay_date, false) as was_payment_ontime,
        coalesce(cc.error_pcc_messages_per_contract > 0, false) as has_customer_contact,
        gc.count_g2n,
        gc.count_deleted_g2n,
        gc.count_g2n_after_payroll_published,
        r.count_rejection,
        r.count_rejected_by_client,
        i.count_items_adjusted_on_payroll_report,
        pd.count_payslips_deleted_after_publishing,
        cc.count_pcc_messages_per_contract,
        cc.error_pcc_messages_per_contract as count_error_pcc_messages_per_contract
    from
        {{ ref('fact_payroll_processing') }} as pp
        left join
            {{ ref('fact_payroll_cycles') }} as pc
            on pp.payroll_event_id = pc.payroll_event_id
        left join
            g2n_by_cycle as gc
            on pp.payroll_event_id = gc.payroll_event_id
        left join
            rejection_metrics as r
            on pp.payroll_event_id = r.payroll_event_id
        left join adjustments_per_payslip as i
            on
                pp.payroll_event_id = i.payroll_event_id
                and pp.contract_oid = i.contract_oid
        left join payslip_deleted as pd
            on
                pp.payroll_event_id = pd.payroll_event_id
                and pp.contract_oid = pd.contract_oid
        left join customers_contact as cc
            on
                pp.payroll_event_id = cc.payroll_event_id
                and pp.contract_oid = cc.contract_oid
),

quality_cat as (
    select
        *,
        {{ dbt_utils.generate_surrogate_key(['payroll_event_id','contract_oid']) }} as unique_key,
        case
            when payment_request_status = 'late' then 'bad'
            when payment_request_status = 'missing_calendar' then 'missing_calendar'
            when payment_request_status = 'missing_payment' then 'missing_payment'
            when
                has_payslip_published_ontime = true
                and was_payment_ontime = true
                and has_g2n_generated_after_payroll_published = false
                and has_customer_contact = false
                and was_rejected = false
                and was_cycle_accurate = true
                then 'perfect'
            else 'satisfactory'
        end as contract_payroll_quality
    from quality_join
),

final as (
    select
        -- IDs
        /* employee / employment fields */
        unique_key,
        employment_payroll_event_id,
        employment_id,
        contract_oid,
        contract_id,
        worker_profile_id,
        worker_user_id,
        /* payroll cycle fields */
        payroll_event_id,
        /* client fields */
        payroll_legal_entity_id,
        organization_id,
        /* G2N fields */
        g2n_report_id,
        /* payout request fields */
        payout_request_id,
        payout_package_id,
        third_party_id,
        /* payslips fields */
        payslip_id,
        payroll_package_id,

        -- STRINGS
        /* employee / employment fields */
        contract_type_main,
        employee_status,
        /* payroll cycle fields */
        payroll_cycle_reference,
        cycle_state,
        payroll_event_type,
        experience_type,
        cycle_action_state,
        payroll_payment_method,
        /* client fields */
        organization_name,
        payroll_legal_entity_name,
        payroll_legal_entity_country_code,
        /* G2N fields */
        /* payout request fields */
        payout_request_status,
        payout_request_payment_timeliness,
        /* payslips fields */
        last_payslip_status,
        /*payroll quality metrics */
        payroll_submission_status,
        payroll_publishing_status,
        payroll_approval_status,
        payslip_publishing_status,
        payment_request_status,
        contract_payroll_quality,

        -- NUMERICS
        /* employee / employment fields */
        /* payroll cycle fields */
        payroll_current_version,
        /* client fields */
        /* G2N fields */
        base_salary,
        gross_pay,
        net_pay,
        paid_through_deel,
        not_paid_through_deel,
        employer_cost,
        funding_amount,
        /* payout request fields */
        payout_request_amount,
        /* payroll quality fields */
        count_g2n,
        count_deleted_g2n,
        count_g2n_after_payroll_published,
        count_rejection,
        count_rejected_by_client,
        count_items_adjusted_on_payroll_report,
        count_payslips_deleted_after_publishing,
        count_pcc_messages_per_contract,
        count_error_pcc_messages_per_contract,


        -- BOOLEANS
        /* employee / employment fields */
        /* payroll cycle fields */
        is_soft_gp_enabled,
        has_embedded_payroll_enabled,
        has_g2n_blocking_errors,
        /* client fields */
        /* G2N fields */
        /* payout request fields */
        last_request_created_at,
        last_request_approved_at,
        last_request_payment_done_at,
        /* payslips fields */
        is_payslip_published_on_time,
        /* payroll quality boolean */
        has_payslip_published_ontime,
        has_g2n_generated_after_payroll_published,
        was_cycle_accurate,
        was_rejected,
        was_payment_ontime,
        has_customer_contact,

        -- DATES
        /* employee / employment fields */
        /* payroll cycle fields */
        cycle_start_date,
        cycle_lock_at,
        cycle_end_date,
        /* client fields */
        /* G2N fields */
        /* payout request fields */
        payout_request_due_date,
        /* payslips fields */
        expected_payslips_published_date,
        expected_pay_date,

        -- TIMESTAMPS
        /* employee / employment fields */
        /* payroll cycle fields */
        payroll_event_created_at,
        /* client fields */
        /* G2N fields */
        /* payout request fields */
        /* payslips fields */
        last_payslip_created_at,
        last_payslip_published_at



    from quality_cat
)

select *
from final
