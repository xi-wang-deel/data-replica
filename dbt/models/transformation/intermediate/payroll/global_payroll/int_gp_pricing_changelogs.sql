-- int_gp_pricing_changelogs.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
  )
}}

{%- set pricing_fields = [
        'breakpoints',
        'currency',
        'feePerCountry',
        'softwareFee',
        'employeeServiceFee',
        'minimumMonthlyFee',
        'treasuryFee'
    ]
-%}

{%- set pricing_field_dict = {
        'id': 'pricing_id',
        'pricingAppliedId': 'pricing_applied_id',
        'breakpoints': 'breakpoint',
        'currency': 'currency',
        'feePerCountry': 'fee_per_country',
        'softwareFee': 'software_fee',
        'employeeServiceFee': 'employee_service_fee',
        'minimumMonthlyFee': 'minimum_monthly_fee',
        'treasuryFee': 'treasury_fee'
    }
-%}

with pricing_changelog as (
    select *
    from {{ ref('stg_deel_pricing__pricing_changelogs') }}
    where product = 'GP'
),

/*
    Start of the logic to prepare the original data source to query the historical pricing data.
    Transformations applied to the datasource:
    - get entity ID from json field new_pricing. The datasource don't have entity ID column and cannot get the data from old_pricing because some records have null value
    - adding an extra record for entities with non-null old_pricing for the first pricing record. The extra record will be the first actual pricing
    - for entities with first pricing record with null old_pricing, the first pricing from datasource will be the first pricing record
*/

-- getting entity ID and ranking pricing per entity
flatten_new_pricing as (
    select
        pc.pricing_changelog_id,
        pc.created_at,
        lf.value:id::string as legal_entity_id,
        lf.value as pricing,
        pc.old_pricing, -- keeping the field for downstream transformation
        row_number() over (partition by lf.value:id::string order by pc.created_at asc) as pricing_order
    from pricing_changelog as pc,
        lateral flatten(input => pc.new_pricing:legalEntities) as lf
),

-- identifying entities with first pricing record having non-null old_pricing
-- for these entities a new record will be added to be the actual first pricing with effective_from date being '1970-01-01' as default
-- and using old_pricing column as pricing values data source
first_row_from_old_pricing as (
    select
        fnp.pricing_changelog_id,
        '1970-01-01' as effective_from,
        fnp.legal_entity_id,
        lf.value as pricing,
        fnp.pricing_order
    from flatten_new_pricing as fnp,
        lateral flatten(input => fnp.old_pricing:legalEntities) as lf
    where
        fnp.pricing_order = 1
        and fnp.old_pricing is not null
        --should match entity ID since the flattened field contains data from different entities
        and lf.value:id::string = fnp.legal_entity_id
),

-- identifying entities with first pricing record having null old_pricing
-- the first pricing row from data source will be the first pricing record from column new_pricing
first_row_from_new_pricing as (
    select
        pricing_changelog_id,
        created_at as effective_from,
        legal_entity_id,
        pricing,
        pricing_order
    from flatten_new_pricing
    where
        pricing_order = 1
        and old_pricing is null
),

entities_with_first_row_from_old_pricing as (
    select distinct legal_entity_id
    from first_row_from_old_pricing
),

-- entities with adjusted first pricing, called here as GROUP ONE, should get the 2nd+ pricing from the first pricing row in data source from new_pricing column
other_rows_entities_group_one as (
    select
        fnp.pricing_changelog_id,
        fnp.created_at as effective_from,
        fnp.legal_entity_id,
        fnp.pricing,
        fnp.pricing_order + 1 as pricing_order --first row will come from old pricing cte so need to adjust the pricing order for these records
    from flatten_new_pricing as fnp
        inner join entities_with_first_row_from_old_pricing as e
            on fnp.legal_entity_id = e.legal_entity_id
),

-- entities with non-adjusted first pricing, called here as GROUP TWO, should get the 2nd+ pricing from the 2nd pricing row in data source and so on for the other pricing rows
other_rows_entities_group_two as (
    select
        fnp.pricing_changelog_id,
        fnp.created_at as effective_from,
        fnp.legal_entity_id,
        fnp.pricing,
        fnp.pricing_order
    from flatten_new_pricing as fnp
        left join entities_with_first_row_from_old_pricing as e
            on fnp.legal_entity_id = e.legal_entity_id
    where
        e.legal_entity_id is null
        and fnp.pricing_order > 1
),

all_pricing_rows as (
    select * from first_row_from_old_pricing
    union all
    select * from first_row_from_new_pricing
    union all
    select * from other_rows_entities_group_one
    union all
    select * from other_rows_entities_group_two
),

/* end of CTEs to prepare the pricing changelog database */

/* Start of logic to get the pricing data and building SCD dimensions */

scd_logic as (
    select
        pricing_changelog_id,
        legal_entity_id,
        effective_from,
        /*
            Multiples entities with multiples pricing rows in data source in the same day (even in the same hour and minute)
             therefore the distinction between them should be in seconds.
            Last pricing record will be the actual pricing record and the data 2999-01-01 will be applied as effective_to by default
         */
        coalesce(lag(effective_from) over (partition by legal_entity_id order by effective_from desc) - interval '1 seconds', '2999-01-01')
            as effective_to,
        pricing,
        pricing_order
    from all_pricing_rows
),

-- getting the fee pricing fields to add to this model
pricing_values as (
    select
        pricing_changelog_id,
        legal_entity_id,
        effective_from,
        effective_to,
        pricing_order,
        pricing,
    {% for field in pricing_fields %} --noqa
        {% set renamed_field = pricing_field_dict[field] %} --noqa
        pricing['pricing']['{{ field }}'] as {{ renamed_field }} --noqa
            {% if not loop.last %},{% endif %} --noqa
    {% endfor %} --noqa
    from scd_logic
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['pricing_order', 'legal_entity_id']) }} as unique_key,
        pricing_changelog_id,
        legal_entity_id,

        -- Strings
        currency::string as currency,
        pricing_order::string as pricing_order,

        -- Numerics
        to_number(fee_per_country, 8, 2) as fee_per_country,
        to_number(software_fee, 8, 2) as software_fee,
        to_number(employee_service_fee, 8, 2) as employee_service_fee,
        to_number(minimum_monthly_fee, 8, 2) as minimum_monthly_fee,

        -- Booleans
        -- Dates
        effective_from,
        effective_to,

        -- Timestamps
        -- Semi-structured data
        breakpoint,
        treasury_fee

    from pricing_values
    where {{ filter_out_test_entity_id('legal_entity_id') }} --removing test entities. Cannot be upstream since entity is defined in this model
)

select *
from final
