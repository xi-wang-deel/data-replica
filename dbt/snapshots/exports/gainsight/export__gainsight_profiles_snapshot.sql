{% snapshot export__gainsight_profiles_snapshot %}

{{ config(
    tags = ['gainsight'],
    target_schema = 'export_gainsight',
    unique_key = 'profile_key',
    strategy = 'check',
    check_cols = 'all',
    invalidate_hard_deletes = true
    )
}}

--------- Import profiles core model ---------
with users as ( -- Todo: keeping legacy code from vitally - need to revisit our internal mapping tables
    select
        p.profile_id,
        p.profile_type,
        ifnull(m.organization_id, p.last_organization_id) as organization_id,
        {{ dbt_utils.generate_surrogate_key(['p.profile_id','ifnull(m.organization_id, p.last_organization_id)','p.profile_type']) }} as profile_key,
        p.last_sf_contact_id,
        p.first_name,
        p.last_name,
        p.created_at,
        p.email,
        p.domain,
        p.domain_type,
        p.country as country_code,
        p.last_paid_invoice as max_invoice_paid_at,
        p.last_login as max_login_at
    from
        {{ ref('dim_profile') }} p
        left join {{ ref('base_profile_organization_mapping') }} m
            on p.profile_id = m.profile_id
            and p.profile_type = m.profile_type
    where
        p.profile_type = 'client'
        and p.email not ilike '%_archived%'
),

--------- Import custom invoice reporting for profiles model ---------
invoice_report_profile as (
    select *
    from {{ ref('int_invoice_report_profile') }}
),

--------- Import organizations model ---------
organizations as (
    select
        organization_id,
        iff(lower(name) = 'null', null, name) as organization_name
    from {{ ref('stg_deel_public__organizations') }}
),

-----------------------
-----------------------

final as (
    select

    -- IDs
        u.profile_id,
        u.organization_id,
        u.last_sf_contact_id,
        u.profile_key,

    -- Strings
        u.profile_type,
        coalesce(o.organization_name, 'Customer did not name organization') as organization_name,
        u.first_name,
        u.last_name,
        u.email,
        u.domain,
        u.domain_type,
        u.country_code,

    -- Numbers
        datediff(day, cast(irp.min_eor_overdue_start as date), current_date) as count_days_eor_outstanding,
        irp.count_eor_overdue_invoices as count_invoices_eor_outstanding,
        irp.usd_amount_eor_overdue_invoices as total_amount_usd_invoices_eor_outstanding,
        datediff(day, cast(irp.min_overdue_start as date), current_date) as count_days_outstanding,
        irp.count_overdue_invoices as count_invoices_outstanding,
        irp.usd_amount_overdue_invoices as total_amount_usd_invoices_outstanding,
        datediff(day, cast(irp.min_pending_start as date), current_date) as count_days_pending,
        irp.count_pending_invoices as count_invoices_pending,
        irp.usd_amount_pending_invoices as total_amount_usd_invoices_pending,
        datediff(day, cast(irp.min_processing_start as date), current_date) as count_days_processing,
        irp.count_processing_invoices as count_invoices_processing,
        irp.usd_amount_processing_invoices as total_amount_usd_invoices_processing,

    -- Timestamps
        irp.min_eor_overdue_start as min_invoice_eor_outstanding_at,
        irp.min_overdue_start as min_invoice_outstanding_at,
        irp.min_pending_start as min_invoice_pending_at,
        irp.min_processing_start as min_invoice_processing_at,
        u.created_at,
        u.max_invoice_paid_at,
        u.max_login_at

    from
        users as u
        left join organizations as o
            on o.organization_id = u.organization_id
        left join invoice_report_profile as irp
            on irp.profile_id = u.profile_id
            and irp.organization_id = u.organization_id

    where u.organization_id is not null

)

select *
from final

{% endsnapshot %}
