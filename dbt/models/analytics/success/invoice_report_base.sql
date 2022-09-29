{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    unique_key = 'invoice_report_base_id',
    tags = ['hourly', 'success']
) }}

-- Description:
-- Base table that holds logic around how team assignment for invoices
    -- For overdue and pending invoices, only show invoices where profile is role ADMIN or CONTROLLER
    -- For processing show invoices to all team members
-- Logic for status types located in base_invoices and fact_invoices

-- Notes:
-- With respect to the above description, this table contains a record per invoice, profile, and team that the profile belongs to.

with base_invoice_report as (
    select
        bt.organization_id,
        inv.team_id,
        inv.eor_team_id,
        tp.profile_id,
        tp.role,
        inv.contract_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.receivable_status,
        inv.due_date,
        inv.amount_usd
    from {{ ref('fact_invoices') }} inv
        join {{ active_snapshot('team_profile_snapshot') }} tp
            on tp.team_id = inv.team_id
        left join {{ ref('base_team') }} bt
            on bt.team_id = inv.team_id
        join {{ ref('fact_contracts') }} fc -- remove deleted contracts
            on fc.contract_id = inv.contract_id
    where inv.receivable_status in ('pending', 'overdue', 'processing')
),

earliest_pending_status as (
    select
        invoice_id,
        min(dbt_valid_from) as min_pending_start
    from {{ ref('invoices_snapshot') }}
    where status = 'pending'
        and shield_shielded_status = 'pending'
        and contract_id > 0
        and amount > 0
        and deleted_at is null
        and _fivetran_deleted = false
    group by 1
),

earliest_processing_status as (
    select
        invoice_id,
        min(dbt_valid_from) as min_processing_start
    from {{ ref('invoices_snapshot') }}
    where (status = 'processing'
        or (status = 'pending'
            and shield_shielded_status = 'processing'))
        and contract_id > 0
        and amount > 0
        and deleted_at is null
        and _fivetran_deleted = false
    group by 1
)

select
    {{ dbt_utils.surrogate_key(['br.profile_id', 'br.invoice_id']) }} as invoice_report_base_id,
    br.organization_id,
    br.team_id,
    br.eor_team_id,
    br.profile_id,
    br.role,
    br.contract_id,
    br.invoice_id,
    br.invoice_oid,
    br.receivable_status,
    br.due_date,
    br.amount_usd,
    case
        when br.receivable_status = 'overdue' then br.due_date -- use due date as min date for overdue invoices
        when br.receivable_status = 'pending' then eps.min_pending_start
        when br.receivable_status = 'processing' then eprs.min_processing_start
    end as min_status_change_at
from base_invoice_report br
    left join earliest_pending_status eps
        on eps.invoice_id = br.invoice_id
    left join earliest_processing_status eprs
        on eprs.invoice_id = br.invoice_id
where (br.receivable_status in ('pending', 'overdue')
   and br.role not in ('ADMIN', 'CONTROLLER')) = false