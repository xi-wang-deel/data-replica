-- rpt_cs_onboarding_readiness.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['daily'],
) }}

with

base_gainsight_deel__success_plan as (
    select
        gsid,
        shield_opportunity_line_item_id_gc as cor_opportunity_line_item_id,
        eor_opportunity_line_item_id_gc as eor_opportunity_line_item_id,
        gp_opportunity_line_item_id_gc as gp_opportunity_line_item_id,
        ic_opportunity_line_item_id_gc as ic_opportunity_line_item_id,
        peo_opportunity_line_item_id_gc as peo_opportunity_line_item_id,
        usp_opportunity_line_item_id_gc as usp_opportunity_line_item_id
    
    from {{ ref('base_gainsight_deel__success_plan') }}
),

contracts as (
    select distinct
        organization_id,
        contract_id,
        lower(primary_product_code) as primary_product_code,
        created_at::date as contract_creation_date,
        start_date::date as contract_start_date

    from {{ ref('dim_contracts') }}

    where lower(primary_product_code) in ('cor', 'eor', 'ic', 'gp', 'peo', 'usp')
),

cso_enriched as (
    select
        cso.unique_key,
        cso.organization_id,
        lower(bo.account_owner_segment) as ao_segment,
        cso.success_plan_id,
        cso.entity_id,
        -- Considering that the entity is not fake if it has a match in dim_legal_entity
        coalesce(
            cso.entity_id = cso.organization_id
            or (
                cso.entity_id is not null
                and dle.legal_entity_id is null
            ),
            false
        ) as is_fake_entity_id,
        lower(cso.primary_product_code) as success_plan_product,
        lower(cso.success_plan_type) as success_plan_type,
        coalesce(
            success_plan_product = 'gp'
            and (
                (
                    cso.sales_expected_first_pay_cycle_quantity > 30
                    and ao_segment in ('mm', 'smb')
                )
                or ao_segment = 'ent'
            ),
            false
        ) as is_specialized_gp,
        lower(cso.success_plan_status) as success_plan_status,
        bgdsp.cor_opportunity_line_item_id,
        bgdsp.eor_opportunity_line_item_id,
        bgdsp.gp_opportunity_line_item_id,
        bgdsp.ic_opportunity_line_item_id,
        bgdsp.peo_opportunity_line_item_id,
        bgdsp.usp_opportunity_line_item_id,
        case
            when lower(cso.primary_product_code) in ('cor', 'shield')
                then bgdsp.cor_opportunity_line_item_id
            when lower(cso.primary_product_code) = 'core'
                then coalesce(
                    bgdsp.cor_opportunity_line_item_id,
                    bgdsp.eor_opportunity_line_item_id,
                    bgdsp.ic_opportunity_line_item_id
                )
            when lower(cso.primary_product_code) = 'eor'
                then bgdsp.eor_opportunity_line_item_id
            when lower(cso.primary_product_code) = 'gp'
                then bgdsp.gp_opportunity_line_item_id
            when lower(cso.primary_product_code) = 'ic'
                then bgdsp.ic_opportunity_line_item_id
            when lower(cso.primary_product_code) = 'peo'
                then bgdsp.peo_opportunity_line_item_id
            when lower(cso.primary_product_code) = 'usp'
                then bgdsp.usp_opportunity_line_item_id
        end as opportunity_line_item_id,
        coalesce(soli.opportunity_id, cso.sf_opportunity_id) as opportunity_id,
        cso.onboarding_project_id,
        so.onboarding_date,
        cso.created_date as success_plan_created_date,
        cso.actual_start_date,
        so.order_form_signed_date,
        soli.order_form_start_date,
        soli.count_parallel_runs,
        cso.of_expected_go_live_date,
        cso.current_expected_go_live_date,
        cso.target_go_live_date,
        cso.actual_go_live_date,
        cso.is_onboarding_delayed,
        dsaoe.gp_upload_documents_step_at::date as gp_upload_documents_step_date,
        dsaoe.gp_add_people_step_at::date as gp_add_people_step_date,
        dsaoe.peo_add_people_step_at::date as peo_add_people_step_date,
        --dsaoe.usp_upload_documents_step_at::date as usp_upload_documents_step_date,
        min(c1.contract_creation_date) as min_cor_contract_creation_date,
        min(
            case
                when date_trunc(month, c1.contract_start_date) = date_trunc(month, cso.of_expected_go_live_date) then c1.contract_creation_date
            end
        ) as min_cor_contract_creation_date_within_first_cycle,
        min(c1.contract_start_date) as min_cor_contract_start_date,
        count(
            distinct
            case
                when date_trunc(month, c1.contract_start_date) = date_trunc(month, cso.of_expected_go_live_date) then c1.contract_id
            end
        ) as count_cor_contracts_created_within_first_cycle,
        count(
            distinct
            case
                when
                    date_trunc(month, c1.contract_start_date) >= date_trunc(month, cso.of_expected_go_live_date)
                    and c1.contract_start_date <= coalesce(cso.closed_date, '9999-12-31')
                    then c1.contract_id
            end
        ) as count_cor_contracts_created,
        min(c2.contract_creation_date) as min_eor_contract_creation_date,
        min(
            case
                when date_trunc(month, c2.contract_start_date) = date_trunc(month, cso.of_expected_go_live_date) then c2.contract_creation_date
            end
        ) as min_eor_contract_creation_date_within_first_cycle,
        min(c2.contract_start_date) as min_eor_contract_start_date,
        count(
            distinct
            case
                when date_trunc(month, c2.contract_start_date) = date_trunc(month, cso.of_expected_go_live_date) then c1.contract_id
            end
        ) as count_eor_contracts_created_within_first_cycle,
        count(
            distinct
            case
                when
                    date_trunc(month, c2.contract_start_date) >= date_trunc(month, cso.of_expected_go_live_date)
                    and c2.contract_start_date <= coalesce(cso.closed_date, '9999-12-31')
                    then c2.contract_id
            end
        ) as count_eor_contracts_created,
        min(c3.contract_creation_date) as min_ic_contract_creation_date,
        min(
            case
                when date_trunc(month, c3.contract_start_date) = date_trunc(month, cso.of_expected_go_live_date) then c3.contract_creation_date
            end
        ) as min_ic_contract_creation_date_within_first_cycle,
        min(c3.contract_start_date) as min_ic_contract_start_date,
        count(
            distinct
            case
                when date_trunc(month, c3.contract_start_date) = date_trunc(month, cso.of_expected_go_live_date) then c3.contract_id
            end
        ) as count_ic_contracts_created_within_first_cycle,
        count(
            distinct
            case
                when
                    date_trunc(month, c3.contract_start_date) >= date_trunc(month, cso.of_expected_go_live_date)
                    and c3.contract_start_date <= coalesce(cso.closed_date, '9999-12-31')
                    then c3.contract_id
            end
        ) as count_ic_contracts_created,
        count(
            distinct
            case
                when date_trunc(month, c4.contract_start_date) = date_trunc(month, cso.of_expected_go_live_date) then c4.contract_id
            end
        ) as count_gp_contracts_created_within_first_cycle,
        count(
            distinct
            case
                when
                    date_trunc(month, c4.contract_start_date) >= date_trunc(month, cso.of_expected_go_live_date)
                    and c4.contract_start_date <= coalesce(cso.closed_date, '9999-12-31')
                    then c4.contract_id
            end
        ) as count_gp_contracts_created,
        count(
            distinct
            case
                when date_trunc(month, c5.contract_start_date) = date_trunc(month, cso.of_expected_go_live_date) then c5.contract_id
            end
        ) as count_peo_contracts_created_within_first_cycle,
        count(
            distinct
            case
                when
                    date_trunc(month, c5.contract_start_date) >= date_trunc(month, cso.of_expected_go_live_date)
                    and c5.contract_start_date <= coalesce(cso.closed_date, '9999-12-31')
                    then c5.contract_id
            end
        ) as count_peo_contracts_created,
        count(
            distinct
            case
                when date_trunc(month, c6.contract_start_date) = date_trunc(month, cso.of_expected_go_live_date) then c6.contract_id
            end
        ) as count_usp_contracts_created_within_first_cycle,
        count(
            distinct
            case
                when
                    date_trunc(month, c6.contract_start_date) >= date_trunc(month, cso.of_expected_go_live_date)
                    and c6.contract_start_date <= coalesce(cso.closed_date, '9999-12-31')
                    then c6.contract_id
            end
        ) as count_usp_contracts_created

    from
        {{ ref('cs_onboarding') }} as cso
        inner join {{ ref('base_organization') }} as bo
            on cso.organization_id = bo.organization_id
        inner join base_gainsight_deel__success_plan as bgdsp
            on cso.success_plan_id = bgdsp.gsid
        left join {{ ref('salesforce_opportunity_line_items') }} as soli
            on opportunity_line_item_id = soli.line_item_id
        left join {{ ref('salesforce_opportunities') }} as so
            on coalesce(soli.opportunity_id, cso.sf_opportunity_id) = so.opportunity_id
        left join {{ ref('dim_signup_and_onboarding_entities') }} as dsaoe
            on cso.entity_id = dsaoe.legal_entity_id
        left join {{ ref('dim_legal_entity') }} as dle
            on cso.entity_id = dle.legal_entity_id
        -- In order to assess whether a certain contract is within the SP scope, we ensure that it starts in the same month as the sales expected go live date
        left join contracts as c1
            on
                cso.organization_id = c1.organization_id
                and cso.primary_product_code in ('cor', 'shield', 'core', 'cor')
                and c1.primary_product_code in ('cor')
                and date_trunc(month, c1.contract_start_date) >= date_trunc(month, cso.of_expected_go_live_date)
        left join contracts as c2
            on
                cso.organization_id = c2.organization_id
                and cso.primary_product_code in ('eor', 'core')
                and c2.primary_product_code = 'eor'
                and date_trunc(month, c2.contract_start_date) >= date_trunc(month, cso.of_expected_go_live_date)
        left join contracts as c3
            on
                cso.organization_id = c3.organization_id
                and cso.primary_product_code in ('ic', 'core')
                and c3.primary_product_code = ('ic')
                and date_trunc(month, c3.contract_start_date) >= date_trunc(month, cso.of_expected_go_live_date)
        left join contracts as c4
            on
                cso.organization_id = c4.organization_id
                and cso.primary_product_code in ('gp')
                and c4.primary_product_code = 'gp'
                and date_trunc(month, c4.contract_start_date) >= date_trunc(month, cso.of_expected_go_live_date)
        left join contracts as c5
            on
                cso.organization_id = c5.organization_id
                and cso.primary_product_code in ('peo')
                and c5.primary_product_code = 'peo'
                and date_trunc(month, c5.contract_start_date) >= date_trunc(month, cso.of_expected_go_live_date)
        left join contracts as c6
            on
                cso.organization_id = c6.organization_id
                and cso.primary_product_code in ('usp')
                and c6.primary_product_code = 'usp'
                and date_trunc(month, c6.contract_start_date) >= date_trunc(month, cso.of_expected_go_live_date)

    where
        -- List of products to be included in the report
        lower(cso.primary_product_code) in ('cor', 'core', 'eor', 'gp', 'ic', 'peo', 'shield', 'usp')
        -- Eliminate manual SPs
        and cso.sf_opportunity_id is not null
        -- Eliminate legacy SPs
        and cso.created_date >= '2024-10-01'

    group by
        all
),

aux as (
    select
        success_plan_id,
        count(distinct opportunity_line_item_id) as count_opportunity_line_items_sp_level

    from cso_enriched

    group by 1
),

-- Change granularity to success_plan_id level - in the future, this change should happen upstream
csoe_transformed as (
    -- Non-Core SPs only have 1 product per success_plan_id - no adjustments required
    select csoe.*

    from cso_enriched as csoe

    where csoe.success_plan_type <> 'core'

    union all

    -- Core SPs have 3 products per success_plan_id

    -- If there is a match for more than 1 opportunity line item, we exclude the success plan altogether

    -- If there is a match for 1 opportunity line item, we take that product
    select csoe.*

    from
        cso_enriched as csoe
        inner join aux
            on csoe.success_plan_id = aux.success_plan_id

    where
        csoe.success_plan_type = 'core'
        and aux.count_opportunity_line_items_sp_level = 1
        and csoe.opportunity_line_item_id is not null

    union all

    -- If there is no match for an opportunity line item, we manually add a 'core' product
    select
        min(csoe.unique_key) as unique_key,
        min(csoe.organization_id) as organization_id,
        min(csoe.ao_segment) as ao_segment,
        csoe.success_plan_id,
        min(csoe.entity_id) as entity_id,
        min(csoe.is_fake_entity_id) as is_fake_entity_id,
        'core' as success_plan_product,
        min(csoe.success_plan_type) as success_plan_type,
        min(csoe.is_specialized_gp) as is_specialized_gp,
        min(csoe.success_plan_status) as success_plan_status,
        min(csoe.cor_opportunity_line_item_id) as cor_opportunity_line_item_id,
        min(csoe.eor_opportunity_line_item_id) as eor_opportunity_line_item_id,
        min(csoe.gp_opportunity_line_item_id) as gp_opportunity_line_item_id,
        min(csoe.ic_opportunity_line_item_id) as ic_opportunity_line_item_id,
        min(csoe.peo_opportunity_line_item_id) as peo_opportunity_line_item_id,
        min(csoe.usp_opportunity_line_item_id) as usp_opportunity_line_item_id,
        min(csoe.opportunity_line_item_id) as opportunity_line_item_id,
        min(csoe.opportunity_id) as opportunity_id,
        min(csoe.onboarding_project_id) as onboarding_project_id,
        min(csoe.onboarding_date) as onboarding_date,
        min(csoe.success_plan_created_date) as success_plan_created_date,
        min(csoe.actual_start_date) as actual_start_date,
        min(csoe.order_form_signed_date) as order_form_signed_date,
        min(csoe.order_form_start_date) as order_form_start_date,
        min(csoe.count_parallel_runs) as count_parallel_runs,
        min(csoe.of_expected_go_live_date) as of_expected_go_live_date,
        min(csoe.current_expected_go_live_date) as current_expected_go_live_date,
        min(csoe.target_go_live_date) as target_go_live_date,
        min(csoe.actual_go_live_date) as actual_go_live_date,
        min(csoe.is_onboarding_delayed) as is_onboarding_delayed,
        min(csoe.gp_upload_documents_step_date) as gp_upload_documents_step_date,
        min(csoe.gp_add_people_step_date) as gp_add_people_step_date,
        min(csoe.peo_add_people_step_date) as peo_add_people_step_date,
        min(csoe.min_cor_contract_creation_date) as min_cor_contract_creation_date,
        min(csoe.min_cor_contract_creation_date_within_first_cycle) as min_cor_contract_creation_date_within_first_cycle,
        min(csoe.min_cor_contract_start_date) as min_cor_contract_start_date,
        min(csoe.count_cor_contracts_created) as count_cor_contracts_created_within_first_cycle,
        min(csoe.count_cor_contracts_created) as count_cor_contracts_created,
        min(csoe.min_eor_contract_creation_date) as min_eor_contract_creation_date,
        min(csoe.min_eor_contract_creation_date_within_first_cycle) as min_eor_contract_creation_date_within_first_cycle,
        min(csoe.min_eor_contract_start_date) as min_eor_contract_start_date,
        min(csoe.count_eor_contracts_created) as count_eor_contracts_created_within_first_cycle,
        min(csoe.count_eor_contracts_created) as count_eor_contracts_created,
        min(csoe.min_ic_contract_creation_date) as min_ic_contract_creation_date,
        min(csoe.min_ic_contract_creation_date_within_first_cycle) as min_ic_contract_creation_date_within_first_cycle,
        min(csoe.min_ic_contract_start_date) as min_ic_contract_start_date,
        min(csoe.count_ic_contracts_created) as count_ic_contracts_created_within_first_cycle,
        min(csoe.count_ic_contracts_created) as count_ic_contracts_created,
        min(csoe.count_gp_contracts_created_within_first_cycle) as count_gp_contracts_created_within_first_cycle,
        min(csoe.count_gp_contracts_created) as count_gp_contracts_created,
        min(csoe.count_peo_contracts_created_within_first_cycle) as count_peo_contracts_created_within_first_cycle,
        min(csoe.count_peo_contracts_created) as count_peo_contracts_created,
        min(csoe.count_usp_contracts_created_within_first_cycle) as count_usp_contracts_created_within_first_cycle,
        min(csoe.count_usp_contracts_created) as count_usp_contracts_created

    from
        cso_enriched as csoe
        inner join aux on csoe.success_plan_id = aux.success_plan_id

    where
        csoe.success_plan_type = 'core'
        and aux.count_opportunity_line_items_sp_level = 0

    group by all
),

csoet_enhanced as (
    select
        unique_key,
        organization_id,
        ao_segment,
        success_plan_id,
        entity_id,
        is_fake_entity_id,
        success_plan_product,
        success_plan_type,
        is_specialized_gp,
        success_plan_status,
        cor_opportunity_line_item_id,
        eor_opportunity_line_item_id,
        gp_opportunity_line_item_id,
        ic_opportunity_line_item_id,
        peo_opportunity_line_item_id,
        usp_opportunity_line_item_id,
        opportunity_line_item_id,
        opportunity_id,
        onboarding_project_id,
        onboarding_date,
        success_plan_created_date,
        case
            when success_plan_product in ('cor', 'shield')
                then min_cor_contract_start_date
            when success_plan_product = 'core'
                then coalesce(min_cor_contract_start_date, min_eor_contract_start_date, min_ic_contract_start_date)
            when success_plan_product = 'eor'
                then min_eor_contract_start_date
            when success_plan_product = 'gp'
                then gp_add_people_step_date
            when success_plan_product = 'ic'
                then min_ic_contract_start_date
            when success_plan_product = 'peo'
                then peo_add_people_step_date
        -- Pending reference field for USP
        end as employee_onboarding_step_completion_date,
        case
            when success_plan_product in ('cor', 'shield')
                then min_cor_contract_creation_date
            when success_plan_product = 'core'
                then coalesce(min_cor_contract_creation_date, min_eor_contract_creation_date, min_ic_contract_creation_date)
            when success_plan_product = 'eor'
                then min_eor_contract_creation_date
            when success_plan_product = 'gp'
                then gp_upload_documents_step_date
            when success_plan_product = 'ic'
                then min_ic_contract_creation_date
            -- The reference field for PEO should be the OBM Assignment Date in Salesforce Onboarding Project - to be replaced whenever possible
            when success_plan_product = 'peo'
                then actual_start_date
            -- USP reference field to be updated
            when success_plan_product = 'usp'
                then actual_start_date
        end as client_ready_date,
        case
            when success_plan_product in ('cor', 'core', 'eor', 'ic', 'shield')
                then dateadd(day, -5, of_expected_go_live_date)
            when success_plan_product = 'gp'
                then iff(
                    is_specialized_gp,
                    dateadd(day, -40, of_expected_go_live_date),
                    dateadd(day, -10, of_expected_go_live_date)
                )
            when success_plan_product = 'peo'
                then dateadd(day, -30, of_expected_go_live_date)
            when success_plan_product = 'usp'
                then dateadd(day, -15, of_expected_go_live_date)
        end as client_ready_deadline_date_of_gld,
        case
            when success_plan_product in ('cor', 'core', 'eor', 'ic', 'shield')
                then dateadd(day, -5, current_expected_go_live_date)
            when success_plan_product = 'gp'
                then iff(
                    is_specialized_gp,
                    dateadd(day, -40, current_expected_go_live_date),
                    dateadd(day, -10, current_expected_go_live_date)
                )
            when success_plan_product = 'peo'
                then dateadd(day, -30, current_expected_go_live_date)
            when success_plan_product = 'usp'
                then dateadd(day, -15, current_expected_go_live_date)
        end as client_ready_deadline_date_current_gld,
        case
            when success_plan_product in ('cor', 'core', 'eor', 'ic', 'shield')
                then dateadd(day, -5, target_go_live_date)
            when success_plan_product = 'gp'
                then iff(
                    is_specialized_gp,
                    dateadd(day, -40, target_go_live_date),
                    dateadd(day, -10, target_go_live_date)
                )
            when success_plan_product = 'peo'
                then dateadd(day, -30, target_go_live_date)
            when success_plan_product = 'usp'
                then dateadd(day, -15, target_go_live_date)
        end as client_ready_deadline_date_target_gld,
        order_form_signed_date,
        order_form_start_date,
        count_parallel_runs,
        of_expected_go_live_date,
        current_expected_go_live_date,
        target_go_live_date,
        actual_go_live_date,
        gp_upload_documents_step_date,
        iff(
            of_expected_go_live_date is null
            or (
                success_plan_product in ('gp', 'peo', 'usp')
                and (
                    entity_id is null
                    or entity_id is not null and is_fake_entity_id
                )
            ),
            false,
            true
        ) as is_data_complete,
        case
            when is_data_complete then 'data is complete'
            when not is_data_complete then
                case
                    when
                        of_expected_go_live_date is null
                        and (
                            success_plan_product in ('gp', 'peo', 'usp')
                            and entity_id is null
                        )
                        then 'missing sales expected go live date | missing entity'
                    when
                        of_expected_go_live_date is null
                        and (
                            success_plan_product in ('gp', 'peo', 'usp')
                            and entity_id is not null
                            and is_fake_entity_id
                        )
                        then 'missing sales expected go live date | fake entity'
                    when
                        of_expected_go_live_date is not null
                        and (
                            success_plan_product in ('gp', 'peo', 'usp')
                            and entity_id is null
                        )
                        then 'missing entity'
                    when
                        of_expected_go_live_date is not null
                        and (
                            success_plan_product in ('gp', 'peo', 'usp')
                            and entity_id is not null
                            and is_fake_entity_id
                        )
                        then 'fake entity'
                    when
                        of_expected_go_live_date is null
                        and (
                            success_plan_product not in ('gp', 'peo', 'usp')
                            or (
                                success_plan_product in ('gp', 'peo', 'usp')
                                and entity_id is not null
                                and not is_fake_entity_id
                            )
                        )
                        then 'missing sales expected go live date'
                end
        end as missing_data_details,
        is_onboarding_delayed,
        coalesce(
            client_ready_date is not null,
            false
        ) as is_client_ready,
        coalesce(
            client_ready_date > client_ready_deadline_date_of_gld
            or (
                client_ready_date is null
                and current_date > client_ready_deadline_date_of_gld
            ),
            false
        ) as is_client_readiness_delay_of_gld,
        coalesce(
            client_ready_date > client_ready_deadline_date_current_gld
            or (
                client_ready_date is null
                and current_date > client_ready_deadline_date_current_gld
            ),
            false
        ) as is_client_readiness_delay_current_gld,
        coalesce(
            client_ready_date > client_ready_deadline_date_target_gld
            or (
                client_ready_date is null
                and current_date > client_ready_deadline_date_target_gld
            ),
            false
        ) as is_client_readiness_delay_target_gld,
        coalesce(
            onboarding_date < order_form_signed_date
            and onboarding_date is not null
            and order_form_signed_date is not null,
            false
        ) as is_onboarding_before_order_form,
        count_cor_contracts_created_within_first_cycle,
        count_cor_contracts_created,
        count_eor_contracts_created_within_first_cycle,
        count_eor_contracts_created,
        count_ic_contracts_created_within_first_cycle,
        count_ic_contracts_created,
        count_gp_contracts_created_within_first_cycle,
        count_gp_contracts_created,
        count_peo_contracts_created_within_first_cycle,
        count_peo_contracts_created,
        count_usp_contracts_created_within_first_cycle,
        count_usp_contracts_created,
        (
            count_cor_contracts_created_within_first_cycle
            + count_eor_contracts_created_within_first_cycle
            + count_ic_contracts_created_within_first_cycle
            + count_gp_contracts_created_within_first_cycle
            + count_peo_contracts_created_within_first_cycle
            + count_usp_contracts_created_within_first_cycle
        ) as count_total_contracts_created_within_first_cycle,
        (
            count_cor_contracts_created
            + count_eor_contracts_created
            + count_ic_contracts_created
            + count_gp_contracts_created
            + count_peo_contracts_created
            + count_usp_contracts_created
        ) as count_total_contracts_created,
        datediff(day, onboarding_date, of_expected_go_live_date) as onboarding_days_of_gld,
        datediff(day, onboarding_date, current_expected_go_live_date) as onboarding_days_current_gld,
        datediff(day, onboarding_date, target_go_live_date) as onboarding_days_target_gld

    from csoe_transformed
),

final as (
    select
        -- IDs --
        unique_key,
        organization_id,
        success_plan_id,
        entity_id,
        cor_opportunity_line_item_id,
        eor_opportunity_line_item_id,
        gp_opportunity_line_item_id,
        ic_opportunity_line_item_id,
        peo_opportunity_line_item_id,
        usp_opportunity_line_item_id,
        opportunity_line_item_id,
        opportunity_id,
        onboarding_project_id,

        -- Strings --
        ao_segment,
        success_plan_product,
        success_plan_type,
        success_plan_status,
        missing_data_details,

        -- Dates --
        onboarding_date,
        success_plan_created_date,
        employee_onboarding_step_completion_date,
        client_ready_date,
        client_ready_deadline_date_of_gld,
        client_ready_deadline_date_current_gld,
        client_ready_deadline_date_target_gld,
        order_form_signed_date,
        order_form_start_date,
        of_expected_go_live_date,
        current_expected_go_live_date,
        target_go_live_date,
        actual_go_live_date,
        gp_upload_documents_step_date,

        -- Booleans --
        is_fake_entity_id,
        is_specialized_gp,
        is_data_complete,
        is_onboarding_delayed,
        is_client_ready,
        is_client_readiness_delay_of_gld,
        is_client_readiness_delay_current_gld,
        is_client_readiness_delay_target_gld,
        is_onboarding_before_order_form,

        -- Numbers --
        count_parallel_runs,
        count_cor_contracts_created_within_first_cycle,
        count_cor_contracts_created,
        count_eor_contracts_created_within_first_cycle,
        count_eor_contracts_created,
        count_ic_contracts_created_within_first_cycle,
        count_ic_contracts_created,
        count_gp_contracts_created_within_first_cycle,
        count_gp_contracts_created,
        count_peo_contracts_created_within_first_cycle,
        count_peo_contracts_created,
        count_usp_contracts_created_within_first_cycle,
        count_usp_contracts_created,
        count_total_contracts_created_within_first_cycle,
        count_total_contracts_created,
        onboarding_days_of_gld,
        onboarding_days_current_gld,
        onboarding_days_target_gld

    from csoet_enhanced
)

select *

from final