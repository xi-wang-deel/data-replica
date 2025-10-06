-- int_deel_it_organization_account_map

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with accounts as (

    select
        id,
        organization_id_deprecated,
        organization_id_uuid,
        trim(lower(organization_name)) as name,
        row_number() over (
            partition by trim(lower(organization_name))
            order by created_date desc
        ) as account_name_created_seq_desc,
        row_number() over (
            partition by
                coalesce(
                    organization_id_uuid,
                    cast(organization_id_deprecated as string)
                )
            order by created_date desc
        ) as organization_id_created_seq_desc
    from {{ ref('stg_hofy_s3__salesforce_accounts') }}
    where
        not is_deleted
        and record_type_id = '0128d000000xjU2AAI'  -- Is Customer

),

organizations as (

    select
        id,
        id_deprecated,
        trim(lower(name)) as name,
        row_number() over (
            partition by trim(lower(name))
            order by created_at desc
        ) as organization_name_created_seq_desc
    from {{ ref('stg_deel_it_public__organizations') }}

),

final as (

    select
        organizations.id as organization_id,
        coalesce(
            accounts_deprecated.id,
            accounts_on_id_uuid.id,
            accounts_on_name.id
        ) as account_id
    from organizations
        full outer join accounts as accounts_deprecated
            on
                organizations.id_deprecated = accounts_deprecated.organization_id_deprecated
                and accounts_deprecated.organization_id_created_seq_desc = 1
                and accounts_deprecated.organization_id_deprecated is not null
        full outer join accounts as accounts_on_id_uuid
            on
                organizations.id = accounts_on_id_uuid.organization_id_uuid
                and accounts_on_id_uuid.organization_id_created_seq_desc = 1
                and accounts_on_id_uuid.organization_id_uuid is not null
        full outer join accounts as accounts_on_name
            on
                coalesce(
                    accounts_on_name.organization_id_uuid,
                    cast(accounts_on_name.organization_id_deprecated as string)
                ) is null
                and organizations.name = accounts_on_name.name
                and accounts_on_name.account_name_created_seq_desc = 1
                and organizations.organization_name_created_seq_desc = 1
                and organizations.name is not null
    where
        organization_id is not null
        and account_id is not null

)

select *
from final
