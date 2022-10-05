{{ config(
    materialized = "table",
    schema = "base",
    tags = ["hourly"],
    unique_key = "organization_id",
) }}

-- Description:
-- Base table for pulling fields from the organization snapshot.

select
    organization_id,
    created_at,
    creator_profile_id,
    name,
    extracted_legal_company_name as legal_company_name,
    replace(replace(coalesce(extracted_legal_company_name, name), ',', ''), '.', '') as legal_company_name_clean,
    extracted_domain as domain,
    type,
    has_early_invoice_processing
from
    {{ active_snapshot('organizations_snapshot') }}
where
    {{ filter_out_test_profile_id('creator_profile_id') }} -- TODO: this should be only in one place before/after snapshot
    and {{ filter_out_test_org_id('organization_id') }} -- TODO: this should be only in one place before/after snapshot
