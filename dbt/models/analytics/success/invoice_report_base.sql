{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "success",
    tags = ["hourly", "success"]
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
    where inv.receivable_status in ('pending', 'overdue', 'processing')
)

select *
from base_invoice_report br
where (br.receivable_status in ('pending', 'overdue')
   and br.role not in ('ADMIN', 'CONTROLLER')) = false