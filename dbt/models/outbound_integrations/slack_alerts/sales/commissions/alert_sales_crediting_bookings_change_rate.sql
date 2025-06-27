-- alert_sales_crediting_bookings_change_rate


{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with monitoring as (
    select *
    from {{ ref('mnt_sales_crediting_bookings_change_rate') }}
),

final as (
    select 
    
        case
            when is_mass_change then
                ':rotating_light: *<!here> Bookings Change Rate Alert!* :rotating_light:  
                The change rate has exceeded the ' || threshold*100 || '% threshold.

                *Current rate:* ' || change_rate ||'  
                *Last update timestamp:* ' || change_timestamp ||'

                This likely indicates a mass insertion or deletion.  
                :warning: As a precaution, the MySales pipeline has been *temporarily paused*.  
                If no action is taken within 24h, the pipeline will resume and the data will be included or removed.

                :mag: *To review the affected records*, run the <https://app.snowflake.com/iawnckz/fk65371/w2gmunqYDvIb#query|this query> using the timestamp above as a filter.

                If you confirm there’s an anomaly, please correct it and check the new rate in the `mnt_sales_crediting_bookings_change_rate` model.  
                If it falls below the threshold, the pipeline will resume in the next run. :white_check_mark:

                If this change is expected (usually due to a policy update), there are two options:

                1. :zap: *Run the DAGs Ad-hoc with an increased threshold:* quick fix to avoid stale data, but the pipeline will remain blocked for 24h due to the spike (Use the `vars` command).
                2. :hammer_and_wrench: *Update the threshold in `mnt_sales_crediting_bookings_change_rate`:* requires a model change but will normalize the flow after the merge.  
                Just remember to revert the threshold to 5% once the 24h window ends.

                If you have any questions, feel free to reach out to <@U08P49XA66P>. :speech_balloon:
                '

            when change_rate >= 0.025 and day(current_date) <> 1 then -- Suppressing alert logic on the 1st day of the month because mass deletions are expected
                ':warning: *Bookings Change Rate Warning - <@U08P49XA66P>* :warning:

                The change rate is currently above 2.5%, which may indicate a mass update or deletion.

                *Current rate:* ' || change_rate ||'  
                *Last update timestamp:* ' || change_timestamp ||'

                Although it hasn’t reached the ' || threshold*100 || '% threshold (so the pipeline is still running as usual) we recommend investigating to ensure there’s no underlying bug or unexpected behavior.
                :mag: *To review the new/deleted records*, run the <https://app.snowflake.com/iawnckz/fk65371/w2gmunqYDvIb#query|this query> using the timestamp above as a filter.
                '

            when threshold <> 0.05 then
                ':information_source: *<!here> Bookings Change Rate Normalized* :information_source:

                The pipeline has resumed as the change rate is now below the threshold.  
                However, we noticed the current threshold is set to ' || threshold*100 || '% , which is different from the default 5%.

                :warning: *Reminder:* If this increase was temporary to accommodate a known change, please do not forget to revert the threshold in `mnt_sales_crediting_bookings_change_rate` back to *5%* as soon as the 24h window has passed.

                Let us know if you need help with the update. :speech_balloon:'

            else -- temporary to test the functionality   
                'This is just a test to see if the results are right.
                Check titles:
                1. :rotating_light: *<!here> Bookings Change Rate Alert!* :rotating_light: 
                2. :warning: *Bookings Change Rate Warning - <@U08P49XA66P>* :warning:
                3. :information_source: *<!here> Bookings Change Rate Normalized* :information_source:
                
                Check values:
                *Current rate:* ' || change_rate ||'  
                *Last update timestamp:* ' || change_timestamp ||'
                Threshold: ' || threshold*100 || '%
                '
            end as output
    from monitoring
)

select *
from final
