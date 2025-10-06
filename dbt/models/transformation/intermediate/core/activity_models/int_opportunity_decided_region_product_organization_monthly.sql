-- int_opportunity_decided_region_product_organization_monthly

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily']
) }}

{% set opportunity_types = ['new_logo', 'expansion', 'cross_sell'] %} --noqa

{% set horsemen = ['Marketing', 'AE', 'SDR', 'Partner'] %} --noqa

-- Import GTM int/stg tables
with accounts as (
    select * from {{ ref('base_salesforce_deel__accounts') }}
),

salesforce_users as (
    select * from {{ ref('stg_salesforce_deel__users') }}
),

line_items as (
    select * from {{ ref('int_salesforce_opportunity_line_items') }}
),

opportunities as (
    select * from {{ ref('int_salesforce_opportunities') }}
),

accounts_enhanced as ( -- Pick out country + segment for accounts so dim country doesn't have to be joined in further down
    select
        a.account_id,
        coalesce(a.organization_id::string, 'no_organization_attributed') as organization_id,
        coalesce(su.region, 'no_region_attributed') as region,
        coalesce(su.sub_region, 'no_sub_region_attributed') as sub_region,
        coalesce(su.segment, 'no_segment_attributed') as segment
    from accounts as a
        left join salesforce_users as su
            on a.account_owner_id = su.user_id
),

final as ( -- Extract opportunity metrics by decided date
    select
        date_trunc('month', o.opportunity_decided_date) as reporting_month,
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'ae.organization_id::text', 'ae.region', 'ae.sub_region',
            'ae.segment', 'li.business_unit', 'li.primary_product_code']) }} as unique_key,
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'ae.organization_id::text', 'li.business_unit',
            'li.primary_product_code']) }} as unique_key_w_org,
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'ae.region', 'ae.sub_region', 'ae.segment',
            'li.business_unit', 'li.primary_product_code']) }} as unique_key_wo_org,
        ae.organization_id,
        ae.region,
        ae.sub_region,
        ae.segment,
        li.business_unit,
        li.primary_product_code,
        count(distinct case when o.is_won then li.opportunity_id end) as opportunities_won,
        count(distinct li.opportunity_id) as opportunities_decided,
        sum(case when o.is_won = true then li.line_item_quantity end) as line_item_quantity_won,
        sum(case when o.is_won = true then li.expected_mrr end) as expected_mrr_won,

        -- Decided by Opportunity Type
        {% for opportunity_type in opportunity_types %}
            count(
                distinct
                case
                    when li.opportunity_type_gtm = '{{ opportunity_type }}' and o.is_won = true
                        then li.opportunity_id
                end
            ) as opportunities_{{ opportunity_type }}_won,
            count(
                distinct
                case
                    when li.opportunity_type_gtm = '{{ opportunity_type }}'
                        then li.opportunity_id
                end
            ) as opportunities_{{ opportunity_type }}_decided,
            sum(
                case
                    when li.opportunity_type_gtm = '{{ opportunity_type }}' and o.is_won = true
                        then li.expected_mrr
                end
            ) as expected_mrr_{{ opportunity_type }}_won,
        {% endfor %}

        -- Decided by Horseman
        {% for horseman in horsemen %}
            count(
                distinct
                case
                    when o.qualifying_horseman = '{{ horseman }}' and o.is_won = true
                        then li.opportunity_id
                end
            ) as opportunities_{{ horseman|lower }}_won,
            count(
                distinct
                case
                    when o.qualifying_horseman = '{{ horseman }}'
                        then li.opportunity_id
                end
            ) as opportunities_{{ horseman|lower }}_decided,
            sum(
                case
                    when o.qualifying_horseman = '{{ horseman }}' and o.is_won = true
                        then li.expected_mrr
                end
            ) as expected_mrr_{{ horseman|lower }}_won,
        {% endfor %}

        -- Decided by Opportunity Type / Horseman
        {% for opportunity_type in opportunity_types %}
            {% for horseman in horsemen %}
                count(
                    distinct
                    case
                        when
                            li.opportunity_type_gtm = '{{ opportunity_type }}'
                            and o.qualifying_horseman = '{{ horseman }}'
                            and o.is_won = true
                            then li.opportunity_id
                    end
                ) as opportunities_{{ opportunity_type }}_{{ horseman|lower }}_won,
                count(
                    distinct
                    case
                        when
                            li.opportunity_type_gtm = '{{ opportunity_type }}'
                            and o.qualifying_horseman = '{{ horseman }}'
                            then li.opportunity_id
                    end
                ) as opportunities_{{ opportunity_type }}_{{ horseman|lower }}_decided,
                sum(
                    case
                        when
                            li.opportunity_type_gtm = '{{ opportunity_type }}'
                            and o.qualifying_horseman = '{{ horseman }}'
                            and o.is_won
                            then li.expected_mrr
                    end
                ) as expected_mrr_{{ opportunity_type }}_{{ horseman|lower }}_won
                {% if not loop.last %}
                    ,
                {% endif %}
            {% endfor %}
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}

    from
        line_items as li
        inner join opportunities as o
            on li.opportunity_id = o.opportunity_id
        inner join accounts_enhanced as ae
            on o.account_id = ae.account_id
    where o.opportunity_decided_date is not null and o.account_id is not null
    group by all
)

select * from final
