-- rpt_organization_product_recommendations

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_public',
    tags = ['daily']
) }}

-- instantiating a list of dictionaries
{% set web_intent_values = [
    {"path": "/hr", "name": "hr_views"},
    {"path": "api", "name": "api_views"},
    {"path": "background-checks", "name": "bgc_views"},
    {"path": "benefits_tool", "name": "benefits_views"},
    {"path": "engage", "name": "engage_views"},
    {"path": "equipment", "name": "equipment_views"},
    {"path": "equity", "name": "equity_views"},
    {"path": "global-payroll", "name": "gp_views"},
    {"path": "hire-contractors", "name": "ic_views"},
    {"path": "hire-employees", "name": "eor_views"},
    {"path": "immigration", "name": "immigration_views"},
    {"path": "integrations", "name": "integrations_views"},
    {"path": "peo-and-us-payroll", "name": "peo_views"},
    {"path": "shield", "name": "shield_views"},
    {"path": "workspace", "name": "wework_views"},
    {"path": "background-check", "name": "bgc_app_views"},
    {"path": "app-store", "name": "integrations_app_views"},
    {"path": "equipment", "name": "equipment_app_views"},
    {"path": "equity", "name": "equity_app_views"},
    {"path": "travel-insurance", "name": "travel_insurance_app_views"},
    {"path": "payments", "name": "expenses_app_views"},
    {"path": "time-off", "name": "time_off_app_views"},
    {"path": "benefits", "name": "benefits_app_views"},
    {"path": "deel-ai", "name": "deelai_app_views"}
] %}

-- instantiating a list of dictionaries, where some values are lists
{% set app_intent_values = [
    {"event_product": "Banner", "event_action": "Learn More", "slide_name": "PeoUS", "name": "peo_learns"},
    {"event_product": "Banner", "event_action": "Learn More", "slide_name": "Immigration", "name": "immigration_learns"},
    {"event_product": "Banner", "event_action": "Learn More", "slide_name": ['Hris', 'HRIS analytics', 'HRIS analytics'], "name": "hr_learns"},
    {"event_product": "Banner", "event_action": "Learn More", "slide_name": "Global Payroll", "name": "gp_learns"},
    {"event_product": "Banner", "event_action": "Learn More", "slide_name": "DeelIQ", "name": "deel_ai_learns"},
    {"event_product": "Upselling", "event_action": "Show me", "slide_name": "deel-api", "name": "api_shows"},
    {"event_product": "Upselling", "event_action": "Show me", "slide_name": ['hofy', 'equipment'], "name": "equipment_shows"},
    {"event_product": "Upselling", "event_action": "Show me", "slide_name": "background-checks", "name": "bgc_shows"},
    {"event_product": "Upselling", "event_action": "Show me", "slide_name": "wework", "name": "wework_shows"},
    {"event_product": "Upselling", "event_action": "Show me", "slide_name": "deelShield", "name": "shield_shows"},
    {"event_product": "Upselling", "event_action": "Show me", "slide_name": "deel-premium", "name": "premium_shows"},
    {"event_product": "Service Hub", "event_action": "Card", "slide_name": "Immigration", "name": "immigration_cards"},
    {"event_product": "Service Hub", "event_action": "Card", "slide_name": ['Equipment', 'Equipment Inventory'], "name": "equipment_cards"},
    {"event_product": "Service Hub", "event_action": "Card", "slide_name": "Background Checks", "name": "bgc_cards"},
    {"event_product": "Service Hub", "event_action": "Card", "slide_name": "Coworking", "name": "wework_cards"},
    {"event_product": "Service Hub", "event_action": "Card", "slide_name": "Global Payroll", "name": "gp_cards"},
    {"event_product": "Service Hub", "event_action": "Card", "slide_name": "Deel Shield", "name": "shield_cards"},
    {"event_product": "Service Hub", "event_action": "Card", "slide_name": "Benefits", "name": "benefits_cards"},
    {"event_product": "Service Hub", "event_action": "Card", "slide_name": "Equity", "name": "equity_cards"},
    {"event_product": "Service Hub", "event_action": "Card", "slide_name": ['API', 'Deel API'], "name": "api_cards"},
    {"event_product": "Service Hub", "event_action": "Card", "slide_name": ['Time off', 'Pulse surveys', 'Connections', 'One-on-ones', 'Announcements', 'Kudos', 'Org Charts', 'Onboarding', 'Referrals'], "name": "engage_cards"}
] %}

-- instantiating a list of dictionaries
{% set product_codes = [
    {"code": "EOR", "name": "eor"},
    {"code": "IC", "name": "ic"},
    {"code": "GP", "name": "gp"},
    {"code": "MOB", "name": "immigration"},
    {"code": "SHD", "name": "shield"},
    {"code": "DHR", "name": "deel_hr"},
    {"code": "PEO", "name": "peo"}
] %}

-- avoiding a full table scan by filtering the data before joining
with int_amplitude_events as (
    select *
    from {{ ref('int_amplitude_events') }}
    where
        (is_deel_internal = false or is_deel_internal is null)
        and page_domain in ('www.deel.com', 'app.deel.com')
        and (
            product is not null or slide_name is not null or event_product is not null
        )
),

base_profile_organization_mapping as (
    select *
    from {{ ref('base_profile_organization_mapping') }}
),

contracts_input as (
    select
        int_contracts.organization_id,
        count(*) as total_contracts_ever
    from
        {{ ref('int_contracts') }} as int_contracts
    group by 1
),

webpage_and_app_intent as (
    select
        base_profile_organization_mapping.organization_id as organization_id,
        -- looping through each condition defined in app_intent_values
        {% for condition in app_intent_values %}
            count(distinct case
                when
                    int_amplitude_events.event_product = '{{ condition.event_product }}'
                    and int_amplitude_events.event_action = '{{ condition.event_action }}'
                    -- if slide_name is a list, use it in an IN clause, else use in an equality condition
                    {% if condition.slide_name is iterable and condition.slide_name is not string %}
                        and int_amplitude_events.slide_name in ('{{ condition.slide_name | join("', '") }}') -- noqa
                    {% else %}
                        and int_amplitude_events.slide_name = '{{ condition.slide_name }}'
                    {% endif %}
                    then int_amplitude_events.event_uuid
            end) as {{ condition.name }},
        {% endfor %}

        -- looping through each condition defined in web_intent_values
    {% for view in web_intent_values %}
            count(distinct case when int_amplitude_events.event_type = 'Page View' and contains(int_amplitude_events.page_path, '{{ view.path }}') then int_amplitude_events.event_uuid end) as {{ view.name }} --noqa
        {% if not loop.last %},{% endif %}
    {% endfor %}

    from int_amplitude_events
        inner join base_profile_organization_mapping
            on
                coalesce(int_amplitude_events.client_profile_uuid, int_amplitude_events.contractor_profile_uuid)
                = base_profile_organization_mapping.profile_id
    where
        base_profile_organization_mapping.organization_id is not null
        and base_profile_organization_mapping.is_organization_admin = true
    group by 1
),

products_of_interest as (
    select
        organization_id,
        count(case when product_name = 'EMPLOYER_OR_RECORD' then product_name end) as eor_interest,
        count(case when product_name = 'CONTRACTOR_MANAGEMENT' then product_name end) as ic_interest,
        count(case when product_name = 'DEEL_HR' then product_name end) as hr_interest,
        count(case when product_name = 'GLOBAL_PAYROLL' then product_name end) as gp_interest,
        count(case when product_name = 'DEEL_ENGAGE' then product_name end) as engage_interest
    from {{ ref('stg_deel_public__organization_products_of_interests') }}
    group by 1
),

opportunities as (
    select
        account_id,
        -- looping through each condition defined in product_codes
        {% for product in product_codes %} --noqa
            count(distinct case when contains(product_code_list, '{{ product.code }}') then opportunity_id end) as {{ product.name }} --noqa
            {% if not loop.last %},{% endif %} --noqa
        {% endfor %} --noqa
    from
        {{ ref('int_salesforce_opportunities') }}
    group by 1
),

contract_measures as (
    select
        organization_id,
        count(distinct contract_country) as contract_countries
    from {{ ref('int_contracts') }}
    group by
        1
),

final as (
    select
        -- org segmentations
        organizations.organization_id,
        case
            when organizations.source ilike '%inbound%' then 'Inbound'
            when organizations.source ilike '%outbound%' then 'Outbound'
            else 'Other'
        end as source_type,
        coalesce(organizations.company_segment, 'SMB') as company_segment,
        coalesce(organizations.company_size_segment, 'No SF Data') as company_size_segment,
        coalesce(countries.sub_region, 'Other') as sub_region,
        datediff('months', organizations.first_payment_date_including_deposits, current_date()) as org_age_in_months,
        organizations.count_entities,
        contracts_input.total_contracts_ever,
        contract_measures.contract_countries,

        -- org product intent
        case
            when
                products_of_interest.hr_interest > 0
                or webpage_and_app_intent.hr_views > 1
                or webpage_and_app_intent.hr_learns > 0
                or opportunities.deel_hr > 0
                then 1
            else 0
        end as deel_hr_intent,
        case
            when
                webpage_and_app_intent.equipment_views > 1
                or webpage_and_app_intent.equipment_shows > 0
                or webpage_and_app_intent.equipment_cards > 0
                or webpage_and_app_intent.equipment_app_views > 1
                then 1
            else 0
        end as equipment_intent,
        case
            when webpage_and_app_intent.travel_insurance_app_views > 1 then 1
            else 0
        end as travel_insurance_intent,
        case
            when
                webpage_and_app_intent.bgc_views > 1 or webpage_and_app_intent.bgc_shows > 0
                or webpage_and_app_intent.bgc_app_views > 1 or webpage_and_app_intent.bgc_cards > 0 then 1
            else 0
        end as bgc_intent,
        case
            when webpage_and_app_intent.expenses_app_views > 1 then 1
            else 0
        end as expenses_intent,
        case
            when
                webpage_and_app_intent.equity_views > 1 or webpage_and_app_intent.equity_app_views > 1 or webpage_and_app_intent.equity_cards > 0
                then 1
            else 0
        end as equity_intent,
        case
            when webpage_and_app_intent.time_off_app_views > 1 or webpage_and_app_intent.equity_cards > 0 then 1
            else 0
        end as time_off_intent,
        case
            when
                webpage_and_app_intent.benefits_views > 1
                or webpage_and_app_intent.bgc_shows > 0
                or webpage_and_app_intent.benefits_app_views > 1
                or webpage_and_app_intent.benefits_cards > 0
                then 1
            else 0
        end as benefits_intent,
        case
            when webpage_and_app_intent.deel_ai_learns > 0 or webpage_and_app_intent.deelai_app_views > 1 then 1
            else 0
        end as deel_ai_intent,
        case
            when
                products_of_interest.gp_interest > 0
                or webpage_and_app_intent.gp_views > 1
                or webpage_and_app_intent.gp_learns > 0
                or webpage_and_app_intent.gp_cards > 0
                or opportunities.gp > 0
                then 1
            else 0
        end as gp_intent,
        case
            when products_of_interest.eor_interest > 0 or webpage_and_app_intent.eor_views > 1 or opportunities.eor > 0 then 1
            else 0
        end as eor_intent,
        case
            when webpage_and_app_intent.peo_views > 1 or webpage_and_app_intent.peo_learns > 0 or opportunities.peo > 0 then 1
            else 0
        end as peo_intent,
        case
            when products_of_interest.ic_interest > 0 or webpage_and_app_intent.ic_views > 1 or opportunities.ic > 0 then 1
            else 0
        end as ic_intent,
        case
            when
                webpage_and_app_intent.shield_views > 1
                or opportunities.shield > 0
                or webpage_and_app_intent.shield_cards > 0
                or webpage_and_app_intent.shield_shows > 0
                then 1
            else 0
        end as shield_intent,
        case
            when
                webpage_and_app_intent.immigration_views > 1
                or opportunities.immigration > 0
                or webpage_and_app_intent.immigration_cards > 0
                or webpage_and_app_intent.shield_shows > 0
                or webpage_and_app_intent.immigration_learns > 0
                then 1
            else 0
        end as immigration_intent,
        case
            when webpage_and_app_intent.engage_views > 1 or webpage_and_app_intent.engage_cards > 0 then 1
            else 0
        end as engage_intent,
        case
            when webpage_and_app_intent.integrations_views > 1 or webpage_and_app_intent.integrations_app_views > 1 then 1
            else 0
        end as integrations_intent,

        -- enabled products
        iff(golden_deel.points_feature_deel_hr > 0, 1, 0) as deel_hr_active,
        iff(golden_deel.points_feature_equipment > 0, 1, 0) as equipment_active,
        iff(golden_deel.points_feature_travel_insurance > 0, 1, 0) as travel_insurance_active,
        iff(golden_deel.points_feature_background_check > 0, 1, 0) as bgc_active,
        iff(golden_deel.points_feature_expenses > 0, 1, 0) as expenses_active,
        iff(golden_deel.points_feature_equity > 0, 1, 0) as equity_active,
        iff(golden_deel.points_feature_time_off > 0, 1, 0) as time_off_active,
        iff(golden_deel.points_feature_benefits > 0, 1, 0) as benefits_active,
        iff(golden_deel.points_feature_deel_ai > 0, 1, 0) as deel_ai_active,
        iff(golden_deel.points_product_gp > 0, 1, 0) as gp_active,
        iff(golden_deel.points_product_eor > 0, 1, 0) as eor_active,
        iff(golden_deel.points_product_peo > 0, 1, 0) as peo_active,
        iff(golden_deel.points_product_ic > 0, 1, 0) as ic_active,
        iff(golden_deel.points_product_ic_shielded > 0, 1, 0) as shield_active,
        iff(golden_deel.points_product_eor_with_mobility > 0, 1, 0) as immigration_active,
        iff(golden_deel.points_product_org_entities > 0, 1, 0) as org_entities_active,
        iff(golden_deel.points_integration_deel_engage > 0, 1, 0) as engage_active,
        iff(golden_deel.points_integration_ats > 0, 1, 0) as ats_integration_active,
        iff(golden_deel.points_integration_bookkeeping > 0, 1, 0) as bookkeeping_integration_active,
        iff(golden_deel.points_integration_calendar > 0, 1, 0) as calendar_integration_active,
        iff(golden_deel.points_integration_company_communications > 0, 1, 0) as company_communications_integration_active,
        iff(golden_deel.points_integration_expense_management > 0, 1, 0) as expense_management_integration_active,
        iff(golden_deel.points_integration_hris > 0, 1, 0) as hris_integration_active,
        iff(golden_deel.points_integration_sso > 0, 1, 0) as sso_integration_active

    from {{ ref('base_organization') }} as organizations
        inner join {{ ref('golden_deel') }} as golden_deel
            on organizations.organization_id = golden_deel.organization_id
        left join {{ ref('stg_seeds_countries') }} as countries
            on organizations.legal_entity_country_code = countries.alpha_2
        left join contract_measures
            on organizations.organization_id = contract_measures.organization_id
        left join webpage_and_app_intent
            on organizations.organization_id = webpage_and_app_intent.organization_id
        left join products_of_interest
            on organizations.organization_id = products_of_interest.organization_id
        left join opportunities
            on organizations.account_id = opportunities.account_id
        left join contracts_input
            on organizations.organization_id = contracts_input.organization_id
)

select * from final
