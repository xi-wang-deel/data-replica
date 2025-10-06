-- int_sales_crediting_arr_audits.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly'],
    enabled = false
) }}


with base_orgs as (
    select * from {{ ref('base_organization') }}
),

pre_audit as (
    select *
    from {{ ref('int_sales_crediting_arr_pre_audit') }}
),

audits as (
    select
        *,
        case
            when credit_at = current_date then dateadd(day, -1, credit_at)
            else credit_at
        end as current_date_crediting_date -- this is needed to make sure we have data for the current day. We need the data at the end of each day but for the current day we take the latest snapshot in daily
    from {{ ref('int_my_sales_audit_requests') }}
    where
        request_created_at >= '2024-12-07'  -- the migration to the new infra happened on 7th Decmeber after the november comp audit had finished
        and topic = 'ARR'
),

owner_meta as (
    select *
    from {{ ref('int_sales_crediting_owner_meta') }}
),

distinct_cred_value_rules as ( -- we have multiple revenue_stream_ids for one crediting_value_rule. Here we just need to have 1 value to show on the audit so can take the max
    select
        crediting_value_rule,
        contract_category,
        max(revenue_stream_id) as revenue_stream_id
    from {{ ref('crediting_value_rev_streams') }}
    group by all
),

audit_overwrites as (
    select
        f.uid,
        a.unique_key,
        f.id,
        f.account_id,
        f.company_name,
        f.organization_id,
        u.crediting_owner_id,

        -- credit info
        f.contract_id::string as contract_id,
        f.crediting_date,
        f.crediting_month,
        f.contract_category,
        f.crediting_value_rule,
        f.revenue_stream_id,
        coalesce(a.credited_arr / 12, f.crediting_mrr) as crediting_mrr,
        coalesce(a.credited_arr, f.crediting_arr) as crediting_arr,

        -- account_info
        f.crediting_window_start,
        f.crediting_window_end,

        -- owner info
        coalesce(a.credited_owner_email, f.crediting_owner_email) as credit_owner_email,
        u.crediting_owner_name,
        u.crediting_role,
        u.crediting_owner_job_title,
        u.crediting_owner_manager,
        coalesce(a.crediting_status, f.crediting_status) as crediting_status,
        true as is_primary_territory,

        -- miscellaneous info
        current_date as snapshot_date,
        true as is_live,
        true as is_admin_synced,
        true as is_audit_override,
        null as audit_file_row,
        true as is_credit_status_due,
        coalesce(a.is_credited, true) as is_credited,
        coalesce(a.split_proportion, 1) as comp_split_proportion,
        coalesce(a.split_credit_rank, 1) as split_credit_rank
    from pre_audit as f

        inner join audits as a
            on
                f.uid = a.uid
                and a.adjustment_type = 'overwrite'

        left join owner_meta as u
            on
                credit_owner_email = u.crediting_owner_email
                and f.current_date_crediting_date = u.partition_date

    where f.crediting_date >= '2024-12-07' -- the migration to the new infra happened on 7th Decmeber after the november comp audit had finished
),

additions as (
    select
        a.unique_key as uid,
        row_number() over (order by a.credit_at, a.organization_id, a.crediting_value_rule, a.unique_key) as id,
        bo.account_id,
        coalesce(bo.account_name, bo.name) as company_name,
        a.organization_id,
        u.crediting_owner_id,

        -- credit info
        null as contract_id,
        a.credit_at::date as crediting_date,
        date_trunc(month, crediting_date) as crediting_month,
        cv.contract_category,
        a.crediting_value_rule,
        cv.revenue_stream_id,
        a.credited_arr / 12 as crediting_mrr,
        a.credited_arr,

        -- account info
        bo.crediting_window_start, -- needed or can be null for additions? 
        bo.crediting_window_end,  -- needed or can be null for additions? 

        -- owner info
        a.credited_owner_email as crediting_owner_email,
        u.crediting_owner_name,
        u.crediting_role,
        u.crediting_owner_job_title,
        u.crediting_owner_manager,
        a.crediting_status,
        true as is_primary_territory,

        -- miscellaneous info
        current_date as snapshot_date,
        true as is_live,
        true as is_admin_synced,
        true as is_audit_override,
        null as audit_file_row,
        true as is_credit_status_due,
        true as is_credited, -- all additional credits approved are is_credited
        coalesce(a.split_proportion, 1) as comp_split_proportion,
        a.split_credit_rank
    from audits as a

        left join owner_meta as u
            on
                a.credited_owner_email = u.crediting_owner_email
                and a.current_date_crediting_date = u.partition_date

        left join base_orgs as bo
            on a.organization_id = bo.organization_id

        left join distinct_cred_value_rules as cv
            on a.crediting_value_rule = cv.crediting_value_rule

    where a.adjustment_type = 'addition'
),

googlesheet_overrides as (
    select
        la.uid,
        null as id,
        la.account_id,
        coalesce(bo.account_name, bo.name) as company_name,
        la.organization_id,
        la.credited_owner_id as crediting_owner_id,

        -- credit info
        la.contract_id::string as contract_id,
        la.credit_at::date as crediting_date,
        date_trunc(month, crediting_date) as crediting_month,
        la.contract_category,
        la.crediting_value_rule,
        la.revenue_stream_id,
        la.credited_mrr as crediting_mrr,
        la.credited_mrr * 12 as crediting_arr,

        -- account info
        la.crediting_window_start,
        la.crediting_window_end,

        -- owner info
        u.crediting_owner_email,
        u.crediting_owner_name,
        la.crediting_role,
        u.crediting_owner_job_title,
        u.crediting_owner_manager,
        la.credit_status as crediting_status,
        la.is_primary_territory,

        -- miscellaneous info
        current_date as snapshot_date,
        true as is_live,
        true as is_admin_synced,
        true as is_audit_override,
        la.sheet_row as audit_file_row,
        null as is_credit_status_due,
        true as is_credited,
        1 as comp_split_proportion,
        1 as split_credit_rank
    from {{ ref('stg_google_sheets_deel__override_mapped_audit_log_adjustment') }} as la
        left join owner_meta as u
            on
                la.credited_owner_id = u.crediting_owner_id
                and crediting_date = u.partition_date

        left join base_orgs as bo
            on la.organization_id = bo.organization_id

    where la.sheet_row >= '8093' --the spreadsheet was used for manual audit entry for some late november audits
),

split_credit_overwrite as ( -- needing to explicitly call this out due to ambiguous.column_count
    select
        a.unique_key as uid,
        a.id,
        a.account_id,
        a.company_name,
        a.organization_id,
        a.crediting_owner_id,

        -- credit info
        a.contract_id::string as contract_id,
        a.crediting_date,
        a.crediting_month,
        a.contract_category,
        a.crediting_value_rule,
        a.revenue_stream_id,
        a.crediting_mrr,
        a.crediting_arr,

        -- account_info
        a.crediting_window_start,
        a.crediting_window_end,

        -- owner info
        a.credit_owner_email,
        a.crediting_owner_name,
        a.crediting_role,
        a.crediting_owner_job_title,
        a.crediting_owner_manager,
        a.crediting_status,
        a.is_primary_territory,

        -- miscellaneous info
        a.snapshot_date,
        a.is_live,
        a.is_admin_synced,
        a.is_audit_override,
        a.audit_file_row,
        a.is_credit_status_due,
        a.is_credited,
        a.comp_split_proportion,
        a.split_credit_rank
    from audit_overwrites as a
    where a.split_credit_rank > 1
),

unioned_addition_overwrite as (
    select * from split_credit_overwrite

    union all

    select * from additions
),

split_addition_then_overwrite as ( -- we need this as an audit can be split then edited 
    select
        p.uid,
        p.id,
        p.account_id,
        p.company_name,
        p.organization_id,
        u.crediting_owner_id,

        -- credit info
        p.contract_id::string as contract_id,
        p.crediting_date,
        p.crediting_month,
        p.contract_category,
        p.crediting_value_rule,
        p.revenue_stream_id,
        coalesce(a.credited_arr / 12, p.crediting_mrr) as crediting_mrr,
        coalesce(a.credited_arr, p.crediting_arr) as crediting_arr,

        -- account_info
        p.crediting_window_start,
        p.crediting_window_end,

        -- owner info
        coalesce(a.credited_owner_email, p.credit_owner_email) as credit_owner_email,
        u.crediting_owner_name,
        u.crediting_role,
        u.crediting_owner_job_title,
        u.crediting_owner_manager,
        -- a.crediting_status,
        coalesce(a.crediting_status, p.crediting_status) as crediting_status,
        true as is_primary_territory,

        -- miscellaneous info
        current_date as snapshot_date,
        true as is_live,
        true as is_admin_synced,
        true as is_audit_override,
        null as audit_file_row,
        true as is_credit_status_due,
        coalesce(p.is_credited, true) as is_credited,
        coalesce(p.comp_split_proportion, 1) as comp_split_proportion,
        coalesce(p.split_credit_rank, 1) as split_credit_rank

    from unioned_addition_overwrite as p

        inner join audits as a
            on
                p.uid = a.uid
                and a.adjustment_type = 'overwrite'

        left join owner_meta as u
            on
                credit_owner_email = u.crediting_owner_email
                and p.crediting_date = u.partition_date
),

final as (
    select * exclude (unique_key)
    from audit_overwrites
    where split_credit_rank = 1 and uid not in (select split_addition_then_overwrite.uid from split_addition_then_overwrite)

    union all

    select * from unioned_addition_overwrite where uid not in (select split_addition_then_overwrite.uid from split_addition_then_overwrite)

    union all

    select * from split_addition_then_overwrite

    union all

    select * from googlesheet_overrides
)

select * from final
-- temp qualify while we figure out best way to dedupe audit requests. Randomly using credit_owner_email to distinguish
-- which is the only column that differs in the observed case
qualify row_number() over (partition by uid order by credit_owner_email desc) = 1
