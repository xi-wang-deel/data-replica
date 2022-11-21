{{ config(
    materialized = "view",
    schema = "product",
    tags = ["hourly", "product"]
) }}

-- Description:
-- Base table for creating union for integration types.
-- Purpose of table is to utilize for analytical purposes.

select
    profile_id,
    profile_type,
    team_id,
    organization_id,
    organization_name,
    accounting_integration_id as integration_id,
    --deprecated
    --service_id,
    'accounting' as category,
    type,
    status,
    reference,
    null as auth,
    null as settings,
    access_token,
    expired_at,
    refresh_token,
    refresh_expired_at,
    data,
    first_bill,
    latest_bill,
    created_at,
    updated_at,
    deleted_at
from {{ ref('product_accounting_integrations') }}

union all

select
    profile_id,
    profile_type,
    null as team_id,
    organization_id,
    organization_name,
    onboarding_integration_id as integration_id,
    --deprecated
    --service_id,
    'onboarding' as category,
    type,
    status,
    reference,
    auth,
    settings,
    null as access_token,
    null as expired_at,
    null as refresh_token,
    null as refresh_expired_at,
    null as data,
    null as first_bill,
    null as latest_bill,
    created_at,
    updated_at,
    deleted_at
from {{ ref('product_onboarding_integrations') }}

union all

select
    profile_id,
    profile_type,
    team_id,
    organization_id,
    organization_name,
    hr_integration_id as integration_id,
    --deprecated
    --service_id,
    'hr' as category,
    type,
    status,
    reference,
    auth,
    settings,
    null as access_token,
    null as expired_at,
    null as refresh_token,
    null as refresh_expired_at,
    null as data,
    null as first_bill,
    null as latest_bill,
    created_at,
    updated_at,
    deleted_at
from {{ ref('product_hr_integrations') }}
