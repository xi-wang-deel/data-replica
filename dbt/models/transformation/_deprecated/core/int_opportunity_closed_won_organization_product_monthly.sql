-- int_opportunity_closed_won_organization_product_monthly.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily'],
    enabled = false
) }}

{% set opportunity_types = [('New Business', 'new_business'), ('Expansion', 'expansion'),
    ('Cross-Sell', 'cross_sell')] %}

{% set horsemen = ['Marketing', 'AE', 'SDR', 'Partner'] %}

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
        coalesce(a.account_company_size_segment, 'no_segment_attributed') as segment
    from accounts as a
        left join salesforce_users as su
            on a.account_owner_id = su.user_id
),

final as ( -- Extract opportunity metrics by closed won date
    select
        date_trunc('month', o.opportunity_close_date) as reporting_month,
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'ae.organization_id', 'li.business_unit',
            'li.primary_product_code']) }} as unique_key,
        ae.organization_id,
        li.business_unit,
        li.primary_product_code,
        count(distinct case when o.stage_name = 'Closed Won' then li.opportunity_id end) as opportunities_closed_won,
        count(distinct li.opportunity_id) as opportunities_closed,
        sum(case when o.stage_name = 'Closed Won' then li.expected_mrr end) as expected_mrr_closed_won,
        sum(case when o.stage_name = 'Closed Won' then li.line_item_quantity end) as line_item_quantity_closed_won,

        -- Closed Won by Opportunity Type
        {% for opportunity_type in opportunity_types %}
            count(
                distinct
                case
                    when li.lifecycle_opportunity_line_item_type = '{{ opportunity_type.0 }}' and o.stage_name = 'Closed Won'
                        then li.opportunity_id
                end
            ) as opportunities_{{ opportunity_type.1 }}_closed_won,
            count(
                distinct
                case
                    when li.lifecycle_opportunity_line_item_type = '{{ opportunity_type.0 }}'
                        then li.opportunity_id
                end
            ) as opportunities_{{ opportunity_type.1 }}_closed,
            sum(
                case
                    when li.lifecycle_opportunity_line_item_type = '{{ opportunity_type.0 }}' and o.stage_name = 'Closed Won'
                        then li.expected_mrr
                end
            ) as expected_mrr_{{ opportunity_type.1 }}_closed_won,
            sum(
                case
                    when li.lifecycle_opportunity_line_item_type = '{{ opportunity_type.0 }}' and o.stage_name = 'Closed Won'
                        then li.line_item_quantity
                end
            ) as line_item_quantity_{{ opportunity_type.1 }}_closed_won,
        {% endfor %}

        -- Closed Won by Horseman
        {% for horseman in horsemen %}
            count(
                distinct
                case
                    when o.qualifying_horseman = '{{ horseman }}' and o.stage_name = 'Closed Won'
                        then li.opportunity_id
                end
            ) as opportunities_{{ horseman|lower }}_closed_won,
            count(
                distinct
                case
                    when o.qualifying_horseman = '{{ horseman }}'
                        then li.opportunity_id
                end
            ) as opportunities_{{ horseman|lower }}_closed,
            sum(
                case
                    when o.qualifying_horseman = '{{ horseman }}' and o.stage_name = 'Closed Won'
                        then li.expected_mrr
                end
            ) as expected_mrr_{{ horseman|lower }}_closed_won,
            sum(
                case
                    when o.qualifying_horseman = '{{ horseman }}' and o.stage_name = 'Closed Won'
                        then li.line_item_quantity
                end
            ) as line_item_quantity_{{ horseman|lower }}_closed_won,
        {% endfor %}

        -- Closed Won by Opportunity Type / Horseman
        {% for opportunity_type in opportunity_types %}
            {% for horseman in horsemen %}
                count(
                    distinct
                    case
                        when
                            li.lifecycle_opportunity_line_item_type = '{{ opportunity_type.0 }}'
                            and o.qualifying_horseman = '{{ horseman }}'
                            and o.stage_name = 'Closed Won'
                            then li.opportunity_id
                    end
                ) as opportunities_{{ opportunity_type.1 }}_{{ horseman|lower }}_closed_won,
                count(
                    distinct
                    case
                        when
                            li.lifecycle_opportunity_line_item_type = '{{ opportunity_type.0 }}'
                            and o.qualifying_horseman = '{{ horseman }}'
                            then li.opportunity_id
                    end
                ) as opportunities_{{ opportunity_type.1 }}_{{ horseman|lower }}_closed,
                sum(
                    case
                        when
                            li.lifecycle_opportunity_line_item_type = '{{ opportunity_type.0 }}'
                            and o.qualifying_horseman = '{{ horseman }}'
                            and o.stage_name = 'Closed Won'
                            then li.expected_mrr
                    end
                ) as expected_mrr_{{ opportunity_type.1 }}_{{ horseman|lower }}_closed_won,
                sum(
                    case
                        when
                            li.lifecycle_opportunity_line_item_type = '{{ opportunity_type.0 }}'
                            and o.qualifying_horseman = '{{ horseman }}'
                            and o.stage_name = 'Closed Won'
                            then li.line_item_quantity
                    end
                ) as line_item_quantity_{{ opportunity_type.1 }}_{{ horseman|lower }}_closed_won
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
    where
        o.opportunity_close_date is not null
        and o.account_id is not null
    group by all
)

select * from final
