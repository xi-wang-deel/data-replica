--Macro: get_default_insights_enabled_at

--   Description:
--   This macro is to produce an estimated insights enabled at based on first deel ai chat time, organization creation timestamp and first deel ai release date
--   for the period between 2023 - 2024 Feb where insights_enabled_at is null

{%- macro get_default_insights_enabled_at(has_insights_enabled,insights_enabled_at,initial_chat_timestamp, org_created_date) -%}
{% set insights_initial_timestamp = "'2023-02-28'" %}

        case
            when
                {{ has_insights_enabled }}
                and {{ insights_enabled_at }} is null                    --insights_enabled_at is always null before 2024 Feb; insights enabled before this date will still have null values in this column
                and {{ initial_chat_timestamp }} is not null              --we believe the first deel ai chat date would be a good estimate of the insight enable timestamp
                then {{ initial_chat_timestamp }}

            when
                {{ has_insights_enabled }}
                and {{ insights_enabled_at }} is null                    --insights_enabled_at is always null before 2024 Feb; insights enabled before this date will still have null values in this column
                and {{ initial_chat_timestamp }} is null                  --if no first initial chat
                and {{ org_created_date }} >= {{ insights_initial_timestamp }}::timestamp     --default to org creation date if its after insights initial timestamp
                then {{ org_created_date }}

            when
                {{ has_insights_enabled }}
                and {{ insights_enabled_at }} is null                    --insights_enabled_at is always null before 2024 Feb; insights enabled before this date will still have null values in this column
                and {{ initial_chat_timestamp }} is null                  --if no first initial chat
                and {{ org_created_date }} < {{ insights_initial_timestamp }}::timestamp      --default to insights initial timestamp if its before insights initial timestamp
                then {{ insights_initial_timestamp }}::timestamp

            else
                {{ insights_enabled_at }}

        end

{% endmacro %}