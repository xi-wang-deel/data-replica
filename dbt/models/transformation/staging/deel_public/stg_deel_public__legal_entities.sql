-- stg_deel_public__legal_entities

{{
  config(
    materialized = 'table',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        le.id as legal_entity_id,
        le.public_id as legal_entity_uuid,
        le.organizationid as organization_id,
        le.vatid as vat_id,
        le.creatorid as creator_profile_id,
        le.individualprofileid as individual_profile_id,
        le.public_id,
        le.payroll_implementation_tracker_board_id,

        -- Strings
        le.vatcountry as legal_entity_country,
        le.name,
        le.entitytype as entity_type,
        le.legaltype as legal_type,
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
        le.email,
        le.payment_method,
        le.postaladdress['city']::string as postal_address_city,
        le.postaladdress['country']::string as postal_address_country,
        coalesce(le.postaladdress['province']::text, le.postaladdress['state']::text) as postal_address_province,
        le.postaladdress['street']::string as postal_address_street,
        le.postaladdress['zip']::string as postal_address_zip,
        le.handover_file_link,
        coalesce(le.handover_status, 'NOT_STARTED') as handover_status,
        le.handover_outcome,
        le.registration_status,
        initcap(le.industry_name) as industry_name,
        initcap(sic_codes.industry) as industry,
        -- 'industry not listed': if SIC is '0000', 'not elsewhere classified', or has a user inputted industry_name
        case
            when
                le.sic_number = '0000' or lower(sic_codes.industry) like '%not elsewhere classified%'
                or le.industry_name is not null then 'industry not listed'
            when le.sic_number is null then null
            else 'auto-filled'
        end as industry_category,
        sic_codes.division,

        -- Numerics
        le.registrationnumber as registration_number,
        le.sic_number,
        le.phone,
        null::varchar as debughash,

        -- Booleans
        le.isdeelshield as is_deel_shield,
        le.is_peo,
        le.useaddressaspostaladdress as is_use_addressas_postal_address,
        le.use_address_as_business_address as is_use_address_as_business_address,
        le.is_gp_expenses_enabled,
        le.onboarded_with_existing_payroll_provider as was_onboarded_with_existing_payroll_provider,
        le.registration_status = 'DRAFT' as is_registration_action_required,
        le.is_eor_local_payments_enabled,
        le.embedded_managed_experience_enabled as has_embedded_managed_experience_enabled,
        coalesce(le.fx_config_enabled, false) as is_fx_config_enabled, --null should be FALSE; validated with Payroll Management eng team

        -- Dates
        -- Timestamps
        le.onboarding_completed_at::timestamp_tz as onboarding_completed_at,
        le.createdat::timestamp_tz as created_at,
        le.updatedat::timestamp_tz as updated_at,
        le.deletedat::timestamp_tz as deleted_at,
        le.archived_at::timestamp_tz as archived_at,
        le."_meta/op" = 'd' as _fivetran_deleted,
        le._record_merged_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        le.registrationaddress as registration_address,
        le.address,
        le.postaladdress as postal_address,
        transform(
            product_codes, x -> --noqa
            case
                when x = 'IMM' then 'mob' --noqa
                when x = 'HCG' or x = 'HCUS' then 'ic' --noqa
                when x = 'DENG' then 'eng' --noqa
                when x = 'DIT' then 'it' --noqa
                when x = 'DHR' then 'dhr' --noqa
                when x = 'DSP' or x = 'OTHR' then 'other' --noqa
                else lower(x) --noqa
            end
        ) as product_codes

    from {{ source('deel_public_stream', 'legalentities') }} as le
        left join {{ ref('bad_entities_data') }} as be
            on le.id = be.entity_id
        left join {{ ref('sic_codes') }} as sic_codes
            on le.sic_number = sic_codes.sic_code
    where
        le."_meta/op" != 'd'
        and le.deletedat is null
        and be.entity_id is null
        and {{ filter_out_test_entity_id('le.id') }}
)

select *
from final
