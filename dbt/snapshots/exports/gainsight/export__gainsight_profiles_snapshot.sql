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
        m.organization_role_list,
        m.is_organization_admin,
        m.poc_type_list,
        m.poc_region_list,
        m.poc_notes_list,
        m.poc_level,
        m.poc_products_list,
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
        u.organization_role_list,
        u.is_organization_admin,
        u.poc_type_list,
        u.poc_region_list,
        u.poc_notes_list,
        u.poc_level,
        u.poc_products_list,

    -- Timestamps
        u.created_at,
        u.max_invoice_paid_at,
        u.max_login_at

    from
        users as u
        left join organizations as o
            on o.organization_id = u.organization_id

    where u.organization_id is not null

)

select *
from final

{% endsnapshot %}
