-- stg_deel_public__legal_entities.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        le.id as legal_entity_id,
        le.organizationid as organization_id,
        le.vatid as vat_id,
        le.vatcountry as legal_entity_country,
        le.creatorid as creator_profile_id,
        le.individualprofileid as individual_profile_id,
        le.public_id,

        le.name,
        le.entitytype as entity_type,
        le.legaltype as legal_type,
        le.registrationnumber as registration_number,

        le.isdeelshield as is_deel_shield,
        replace(le.address['country'], '"', '') as country_code,
        coalesce(
            replace(
                coalesce(le.address['province']::text, le.address['state']::text),
                '"',
                ''
            ),
            replace(
                coalesce(le.postaladdress['province']::text, le.postaladdress['state']::text),
                '"',
                ''
            )
        ) as province,
        replace(le.address['city'], '"', '') as city,
        replace(le.address['street'], '"', '') as street,
        replace(le.address['zip'], '"', '') as zip,
        le.useaddressaspostaladdress as is_use_addressas_postal_address,
        le.is_gp_expenses_enabled,
        le.onboarded_with_existing_payroll_provider as was_onboarded_with_existing_payroll_provider,
        le.onboarding_completed_at,

        le.email,
        le.phone,
        le.debughash,

        le.registrationaddress as registration_address,
        le.address,
        le.postaladdress as postal_address,
        le.payment_method,

        le.createdat as created_at,
        le.updatedat as updated_at,
        le.deletedat as deleted_at,
        le._fivetran_deleted,
        le._fivetran_synced
    from {{ source('deel_public', 'legalentities') }} as le
        left join {{ ref('bad_entities_data') }} as be
            on le.id = be.entity_id
    where
        le._fivetran_deleted = false
        and le.deletedat is null
        and be.entity_id is null
        and {{ filter_out_test_entity_id('le.id') }}
)

select *
from final
