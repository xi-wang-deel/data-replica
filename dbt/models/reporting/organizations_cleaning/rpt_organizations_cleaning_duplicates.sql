-- rpt_organizations_cleaning_duplicates.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    unique_key = 'organization_id',
    tags = ['weekly', 'core']
  )
}}

-- flatten the organization_admin_emails array for every organization (grain: 1 line per admin in organization),
-- and retrieve email domain (part after the @ in the email)
with organizations_admins_emails_flattened as (
    select
        o.organization_id,
        trim(fl.value) as admin_email,
        iff(contains(admin_email, '@'), split_part(admin_email, '@', 2)::varchar, null) as admin_email_domain
    from {{ ref('dim_organization') }} as o,
        lateral flatten(INPUT => split(o.organization_admin_emails, ',')) as fl
),

-- extract the most frequent occurrence (mode) of the email domain for every organization
organizations_most_frequent_email_domain as (
    select
        organization_id,
        mode(admin_email_domain) as most_frequent_email_domain,
        count(*) as nb_admins_on_organization
    from organizations_admins_emails_flattened
    group by 1
),

-- enrich organizations with duplicates information
join_organizations_with_duplicates as (
    select
        o.organization_id,
        o.organization_uuid,
        datediff(month, o.created_date, current_date) as months_since_org_creation,
        coalesce(o.total_contracts_ever > 0, false) as has_contracts,
        coalesce(o.total_revenue > 0, false) as has_revenue,
        iff(o.first_real_invoice_created_at is not null, true, false) as has_real_invoices,
        coalesce(omfed.nb_admins_on_organization, 0) as nb_admins_on_organization,
        omfed.most_frequent_email_domain,

        iff(
            omfed.organization_id is not null,
            count(*) over (partition by omfed.most_frequent_email_domain) > 1,
            false
        ) as has_duplicates,

        iff(
            has_duplicates,
            count(*) over (partition by omfed.most_frequent_email_domain),
            null
        ) as nb_duplicates,

        iff(
            has_duplicates
            and months_since_org_creation >= 6
            and (not has_revenue)
            and (not has_contracts)
            and (not has_real_invoices),
            true, false
        ) as is_dead_organization

    from {{ ref('dim_organization') }} as o
        left join organizations_most_frequent_email_domain as omfed on o.organization_id = omfed.organization_id
),

final as (
    select
        organization_id,
        organization_uuid,
        nb_admins_on_organization,
        most_frequent_email_domain,
        nb_duplicates,
        is_dead_organization,
        iff(
            is_dead_organization,
            array_agg(iff(is_dead_organization, null, organization_id))
                over (partition by most_frequent_email_domain),
            null
        ) as non_dead_duplicates_organizations,
        iff(
            is_dead_organization,
            null,
            array_remove(array_agg(organization_id) over (partition by most_frequent_email_domain), organization_id)
        ) as list_duplicates_organizations

    from join_organizations_with_duplicates
    where has_duplicates = true
)

select *
from final
