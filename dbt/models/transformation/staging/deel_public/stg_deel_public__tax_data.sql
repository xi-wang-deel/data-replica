-- stg_deel_public__tax_data.sql

{{
    config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
    )
}}

with final as (
    select
        -- IDs
        id as tax_data_id,
        profile_id,
        contract_id,

        -- Strings
        type as tax_data_type,
        data['fundName']::text as fund_name,
        data['smsfName']::text as smsf_name,
        data['usi']::text as usi,
        data['smsfStreet']::text as smsf_street,
        data['state']::text as smsf_state,
        data['zip']::text as smsf_zip,

        -- Integers
        data['fundAbnNumber']::int as fund_abn_number,
        data['superFundMembershipNumber']::int as super_fund_membership_number,
        data['tfn']::int as tfn,
        data['smsfAbnNumber']::int as smsf_abn_number,
        data['smsfAccountNumber']::int as smsf_account_number,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi Structured Data
        data

    from {{ source('deel_public_stream', 'tax_data') }}
    where "_meta/op" != 'd'
)

select *
from final
