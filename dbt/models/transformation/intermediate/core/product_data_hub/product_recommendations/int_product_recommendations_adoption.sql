-- int_product_recommendations_adoption.sql
{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['core', 'product_data_hub'],
  )
}}

with recommendation_cycles as (
    select * from {{ ref('int_product_recommendation_cycles') }}
),

adoptions as (
    select * from {{ ref('int_pdh_unified') }}
    where metric_category = 'adoption'
),

-- This part filters out the recommendation cycles that are "faulty" in the sense that the recommendation is made even though the organization
-- actually adopted feature. We want to filter them out if this is the case to not skew the results.

faulty_recommendation_cycles as (
    select rc.*
    from recommendation_cycles as rc
        inner join adoptions as fud
            on
                rc.organization_id = fud.organization_id
                and rc.product = fud.feature_name
                and fud.reporting_date between rc.first_recommendation_date - interval '2 day' and rc.first_recommendation_date
                and fud.is_adopted
),

recommendation_cycles_refined as (
    select rc.*
    from recommendation_cycles as rc
        left join faulty_recommendation_cycles as ac
            on
                rc.cycle_number = ac.cycle_number
                and rc.organization_id = ac.organization_id
                and rc.recommendation_channel = ac.recommendation_channel
                and rc.product = ac.product
    where ac.cycle_number is null --filter out the faulty recommendation cycles
),

-- Join recommendation cycles with adoption data while matching the adoption closest to the recommendation cycle
adoption_and_recommendation as (
    select
        rc.cycle_number,
        rc.organization_id,
        rc.product,
        rc.recommendation_channel,
        rc.recommendation_count,
        rc.avg_recommendation_rank,
        rc.impression_count,
        rc.click_count,
        rc.first_recommendation_date::date as first_recommendation_date,
        rc.last_recommendation_date::date as last_recommendation_date,
        min(fud.reporting_date) as adoption_date, -- date when the recommendation cycle matches with the first adoption date.
        iff(adoption_date is not null, true, false) as was_successfull
    from recommendation_cycles_refined as rc
        left join adoptions as fud
            on
                rc.organization_id = fud.organization_id
                and rc.product = fud.feature_name
                -- Check if the adoption happened during the current cycle or after, up until the next cycle (if any)
                and rc.first_recommendation_date <= fud.reporting_date
                and (
                    fud.reporting_date <= (
                        -- Join on adoption happening until the start of the next recommendation cycle
                        select min(next_rc.first_recommendation_date)
                        from recommendation_cycles_refined as next_rc
                        where
                            next_rc.organization_id = rc.organization_id
                            and next_rc.product = rc.product
                            and next_rc.recommendation_channel = rc.recommendation_channel
                            and next_rc.cycle_number > rc.cycle_number
                    )
                    or
                    fud.reporting_date <= coalesce((
                        -- Join on the closest adoption if there is no next recommendation cycle
                        select min(next_rc.first_recommendation_date)
                        from recommendation_cycles_refined as next_rc
                        where
                            next_rc.organization_id = rc.organization_id
                            and next_rc.product = rc.product
                            and next_rc.recommendation_channel = rc.recommendation_channel
                            and next_rc.cycle_number > rc.cycle_number
                    ), fud.reporting_date)
                )
                and fud.is_adopted
    group by all
),


------- Merging of Recommendation Cycles: PART 1 & PART 2
--We want to merge cycles together as we don't care about the individual cycles that didn't result in an adoption (except the latest cycle). Those consecutive cycles can just be treated as one, together with the following cycle that had an adoption.

----- PART 1
-- Part 1: Merge all consecutive no adoption cycles into 1 single cycle. 
-- Example: 
-- cycle 1 -> 01.01.24 - 05.01.2024 (No adoption), 
-- cycle 2 -> 01.18.24 - 05.25.2024 (No adoption)
-- desired outcome, merge cycle 1 and 2 -> 01.01.24 - 05.25.202 (No adoption)

--Below CTEs create an infrastructure to merge the consecutive recommendation cycles that doesn't have any adoption, into 1 single cycle

-- Identify recommendation cycles with no adoption
ranked_data as (
    select
        *,
        cycle_number - row_number() over (partition by organization_id, product, recommendation_channel order by cycle_number) as grp -- grouping non-adopted cycles together
    from adoption_and_recommendation
    where adoption_date is null -- filter for non-adopted cycles
),

-- Group cycles that have no adoption into a single record
grouped_noadoption as (
    select
        t.*,
        case
            when r.grp is not null then min(r.cycle_number) over (partition by r.organization_id, r.product, r.recommendation_channel, r.grp)
        end as grouped_no_adoption -- assign a grouped identifier for non-adoption periods
    from adoption_and_recommendation as t
        left join ranked_data as r
            on
                t.organization_id = r.organization_id
                and t.product = r.product
                and t.recommendation_channel = r.recommendation_channel
                and t.cycle_number = r.cycle_number
),


-- Merges recommendation cycles with no adoption into grouped records. Take first_recommendation_date from the earliest cycle and all other data from the latest cycle. 
merged_noadoption as (
    -- merge recommendation cycles with no adoption into a single row
    select
        max(cycle_number) as cycle_number,
        grouped_no_adoption,
        organization_id,
        product,
        recommendation_channel as recommendation_channel,
        sum(recommendation_count) as recommendation_count, -- sum up individual recommendation count of each cycle together.
        sum(impression_count) as impression_count, -- sum up individual impression count  of each cycle together.
        sum(click_count) as click_count, -- sum up individual click count  of each cycle together.
        avg(avg_recommendation_rank) as avg_recommendation_rank,
        min(first_recommendation_date)::date as first_recommendation_date,
        max(last_recommendation_date)::date as last_recommendation_date,
        max(adoption_date) as adoption_date,
        max(was_successfull) as was_successfull
    from grouped_noadoption
    where grouped_no_adoption is not null
    group by all

    -- take all other rows as is
    union all
    select
        cycle_number,
        grouped_no_adoption,
        organization_id,
        product,
        recommendation_channel,
        recommendation_count,
        impression_count,
        click_count,
        avg_recommendation_rank,
        first_recommendation_date,
        last_recommendation_date,
        adoption_date,
        was_successfull
    from grouped_noadoption
    where grouped_no_adoption is null
),


------- Part 2
-- Part 2: Merge the no adoption cycle (made a single record in Part 1) with the consecutive adoption cycle (if any)
-- Example: 
-- cycle 1 -> 01.01.24 - 05.25.202 (No adoption) (Merged cycle from PART 1)
-- cycle 2 -> 02.06.24 - 02.14.2024 (Adoption: 02.19.2024)
-- desired outcome, merge cycle 1 and 2 -> 01.01.24 - 02.14.2024 (Adoption: 02.19.2024)

--Below CTEs create an infrastructure to merge the recommendation cycle that doesn't have any adoption  with the following cycle that has adoption into 1 single cycle.

-- Identify the following cycle
base_data as (
    select
        cycle_number,
        grouped_no_adoption,
        organization_id,
        product,
        recommendation_channel,
        recommendation_count,
        impression_count,
        click_count,
        avg_recommendation_rank,
        first_recommendation_date,
        last_recommendation_date,
        adoption_date,
        was_successfull,
        lead(adoption_date)
            over (partition by organization_id, product, recommendation_channel order by first_recommendation_date)
            as next_adoption_date,
        lead(was_successfull)
            over (partition by organization_id, product, recommendation_channel order by first_recommendation_date)
            as next_was_successfull,
        lead(recommendation_count)
            over (partition by organization_id, product, recommendation_channel order by first_recommendation_date)
            as next_recommendation_count,
        lead(impression_count)
            over (partition by organization_id, product, recommendation_channel order by first_recommendation_date)
            as next_impression_count,
        lead(click_count)
            over (partition by organization_id, product, recommendation_channel order by first_recommendation_date)
            as next_click_count,
        lead(last_recommendation_date)
            over (partition by organization_id, product, recommendation_channel order by first_recommendation_date)
            as next_last_recommendation_date,
        lead(avg_recommendation_rank)
            over (partition by organization_id, product, recommendation_channel order by avg_recommendation_rank)
            as next_avg_recommendation_rank
    from merged_noadoption
),


-- Merges recommendation cycles with no adoption with next cycle that has adoption. Take first_recommendation_date from the earliest cycle and all other data from the latest cycle. 
merged_data as (
    -- merge cycles
    select
        organization_id,
        product,
        recommendation_channel,
        first_recommendation_date,
        coalesce(next_last_recommendation_date, last_recommendation_date) as last_recommendation_date,
        recommendation_count + coalesce(next_recommendation_count, 0) as recommendation_count,
        impression_count + coalesce(next_impression_count, 0) as impression_count,
        click_count + coalesce(next_click_count, 0) as click_count,
        (((coalesce(next_recommendation_count, 0) * coalesce(next_avg_recommendation_rank, 0))) + (recommendation_count * avg_recommendation_rank))
        / (recommendation_count + coalesce(next_recommendation_count, 0)) as avg_recommendation_rank,
        coalesce(next_adoption_date, adoption_date) as adoption_date,
        coalesce(next_was_successfull, was_successfull) as was_successfull
    from base_data
    where adoption_date is null

    -- take all other rows as is
    union all
    select
        organization_id,
        product,
        recommendation_channel,
        first_recommendation_date,
        last_recommendation_date,
        recommendation_count,
        impression_count,
        click_count,
        avg_recommendation_rank,
        adoption_date,
        was_successfull
    from base_data
    where
        adoption_date is not null
        and not exists (
            select 1
            from base_data as b
            where
                b.organization_id = base_data.organization_id
                and b.product = base_data.product
                and b.recommendation_channel = base_data.recommendation_channel
                and b.first_recommendation_date < base_data.first_recommendation_date
                and b.adoption_date is null
        )
),

-- Reassign cycle numbers, now that some rows are merged into one.
final_cycles as (
    select
        dense_rank()
            over (partition by organization_id, product, recommendation_channel order by first_recommendation_date, last_recommendation_date)
            as cycle_number,
        *
    from merged_data
),

-- Add current total revenue per feature per org after the adoption date until today
total_revenue as (
    select
        final_cycles.*,
        sum(revenue.revenue_in_usd) as total_revenue_in_usd
    from final_cycles
        left join {{ ref('int_product_features_revenue_streams') }} as pdfrs
            on final_cycles.product = pdfrs.feature_name
        left join {{ ref('fact_revenues_base') }} as revenue
            on
                pdfrs.revenue_stream_id = revenue.revenue_stream_id
                and final_cycles.organization_id = revenue.organization_id
                and revenue.revenue_date between final_cycles.adoption_date and current_date
                and final_cycles.cycle_number = 1 -- we only take the 1st cycle with the adoption to compute revenue
    group by all
)


select
    {{ dbt_utils.generate_surrogate_key(['cycle_number', 'organization_id', 'product', 'recommendation_channel']) }} as unique_key,
    *
from total_revenue
