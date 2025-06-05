-- int_integration_syncs.sql

{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['bi_daily']
  )
}}

-- Deel-built integrations except accounting
with integrations as (

    select
        integration_id,
        organization_id,
        integration_name,
        integration_category,
        integration_created_at,
        integration_activated_at,
        integration_connected_at,
        integration_deleted_at

    from {{ ref('int_integrations_base') }}
    where
        integration_built_by = 'deel'
        and integration_category != 'accounting'
        and integration_connected_at is not null

),

syncs as (

    select
        event_id as sync_id,
        resource_id,
        integration_id,
        external_employee_id,
        raw_external_employee_id,
        legal_entity_id,
        contract_id,
        event_type as sync_item,
        event_status as sync_status,
        error_message,
        error_type,
        is_synced,
        is_error,
        is_gp_resource,
        is_deleted,
        has_solution,
        event_created_at as sync_created_at

    from {{ ref('stg_deel_integrations__events') }}
    where event_category = 'sync'

),

final as (

    select
        syncs.sync_id,
        syncs.resource_id,
        integrations.integration_id,
        integrations.organization_id,
        syncs.external_employee_id,
        syncs.raw_external_employee_id,
        syncs.legal_entity_id,
        syncs.contract_id,
        integrations.integration_name,
        integrations.integration_category,
        syncs.sync_status,
        syncs.sync_item,
        syncs.error_message,
        syncs.error_type,
        case
            when syncs.is_error = true and syncs.is_gp_resource = true  -- for GP errors only
                then
                    case
                        when syncs.error_message like any (
                            '%cost center id of cost centers%', '%contract: missing columns%',
                            '%legal entity country does not permit%', '%not able to process one time payment%',
                            '%address line 1: missing value%', '%email: missing value%',
                            '%email already exists in this organization%'
                        ) then 'client preventable error'
                        when syncs.error_message like any (
                            '%eligible for rehire%', '%terminationtypeid of employment information history%',
                            '%employmentstatus of employment information history%', '%termination type:%',
                            '%employment type:%', '%state:%'
                        ) then 'product preventable error'
                        when syncs.error_message like any (
                            '%no employment payroll events found for employment%', '%something went wrong, please try again later%',
                            '%invalid method data%', '%request failed with status code 500%',
                            '%current transaction is aborted%', '%input validation failed%'
                        ) then 'undefined error'
                        else 'uncategorized'
                    end
        end as error_category,
        syncs.is_synced,
        syncs.is_error,
        syncs.is_gp_resource,
        syncs.is_deleted,
        syncs.has_solution,
        syncs.sync_created_at,
        integrations.integration_created_at,
        integrations.integration_connected_at,
        integrations.integration_activated_at,
        integrations.integration_deleted_at

    from integrations
        inner join syncs on integrations.integration_id = syncs.integration_id

)

select *
from final
