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

with users as ( -- keeping legacy code from vitally - need to revisit our internal mapping tables
    select
        p.profile_id,
        p.profile_type,
        ifnull(m.organization_id, p.last_organization_id) as organization_id,
        {{ dbt_utils.surrogate_key(['p.profile_id','ifnull(m.organization_id, p.last_organization_id)','p.profile_type']) }} as profile_key,
        p.last_sf_contact_id,
        p.created_at,
        p.email,
        p.domain,
        p.domain_type,
        p.country as country_code,
        p.last_paid_invoice,
        p.last_login
    from
        {{ ref('dim_profile') }} p
        left join {{ ref('base_profile_organization_mapping') }} m
            on p.profile_id = m.profile_id
            and p.profile_type = m.profile_type
    where p.profile_type = 'client'
),

invoice_report_profile as (
    select *
    from {{ ref('int_invoice_report_profile') }}
),

organizations as (
    select
        organization_id,
        name
    from {{ ref('stg_deel_public__organizations') }}
),

final as (
    select

    -- IDs
        u.profile_id,
        u.organization_id,
        u.last_sf_contact_id,
        u.profile_key,

    -- Strings
        u.profile_type,
        org.name as organization_name,
        u.email,
        u.domain,
        u.domain_type,
        u.country_code,

    -- Numbers
        datediff(day, cast(irp.min_eor_overdue_start as date), current_date) as count_days_eor_outstanding,
        irp.count_eor_overdue_invoices as count_eor_outstanding_invoices,
        irp.usd_amount_eor_overdue_invoices as total_invoice_amount_usd_eor_outstanding_invoices,
        datediff(day, cast(irp.min_overdue_start as date), current_date) as count_days_outstanding,
        irp.count_overdue_invoices as count_outstanding_invoices,
        irp.usd_amount_overdue_invoices as total_invoice_amount_usd_outstanding_invoices,
        datediff(day, cast(irp.min_pending_start as date), current_date) as count_days_pending,
        irp.count_pending_invoices,
        irp.usd_amount_pending_invoices,
        datediff(day, cast(irp.min_processing_start as date), current_date) as count_days_processing,
        irp.count_processing_invoices,
        irp.usd_amount_processing_invoices,

    -- Timestamps
        irp.min_eor_overdue_start as min_eor_outstanding_start,
        irp.min_overdue_start as min_outstanding_start,
        irp.min_pending_start,
        irp.min_processing_start,
        u.created_at,
        u.last_paid_invoice,
        u.last_login

    from
        users as u
        left join organizations as org
            on org.organization_id = u.organization_id
        left join invoice_report_profile as irp
            on irp.profile_id = u.profile_id
            and irp.organization_id = u.organization_id

    where u.organization_id is not null

)

select *
from final

{% endsnapshot %}
