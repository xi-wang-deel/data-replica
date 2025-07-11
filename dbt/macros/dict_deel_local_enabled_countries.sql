/*
    -- dict_deel_local_enabled_countries.sql

    This macro, dict_deel_local_enabled_countries, determines whether a given country is
    considered "enabled" for Deel Local services based on a reference date and optional
    conditions.

    Parameters:
    - country_col (required): The column representing the country code (e.g., 'AE', 'ZA').
    - date_col (optional): A column containing dates. If provided, a country is only considered
      enabled if the date is on or after the configured launch date for that country.
    - vendor_col (optional): A column representing the vendor. If provided, a country is only
      enabled if the vendor is 'PAYSPACE'.

    Behavior:
    - The macro returns a `case` statement that checks if the provided country is in a predefined
      mapping with its corresponding enablement date.
    - If `date_col` is provided, the condition ensures the date is after the enablement date.
    - If `vendor_col` is provided, the condition ensures the vendor is 'PAYSPACE'.
    - Returns `true` if all conditions are met for a country; otherwise, returns `false`.

    Macro Objective:
    - This macro was created to identify if an entity or a payroll cycle has Deel Local enabled.
    - To check if the entity has DL enabled, just need to check the country of the entity
    - To check if the payroll cycle has DL enabled, need to check the country of entity, the cycle start date and the payroll cycle vendor

    You can update the country-date mappings directly in the macro as needed
    Macro with hard-coded dictionary with countries with Deel Local (payspace) enabled and
        the date when the DL was enabled.
    Sheets with values to update on a quarterly basis:
        https://docs.google.com/spreadsheets/d/1ybHwOoa_0VMuxKTj_s4Xqf8NexIPlRiRmG7b030-x8Y/edit?gid=1847545775#gid=1847545775
    Slack channel: #temp-native-engines-payroll-dashboard

 */

{% macro dict_deel_local_enabled_countries(country_col, date_col=None, vendor_col=None) %}
    {% set mapping = {
        'AE': '2023-06-01',
        'AO': '2025-05-01',
        'CA': '2024-10-01',
        'CI': '2025-05-01',
        'CM': '2025-05-01',
        'EG': '2024-08-01',
        'GH': '2025-05-01',
        'KE': '2025-05-01',
        'MA': '2025-05-01',
        'MG': '2025-05-01',
        'MU': '2025-05-01',
        'NA': '2025-05-01',
        'NG': '2025-05-01',
        'RW': '2025-05-01',
        'SG': '2023-11-01',
        'SN': '2025-05-01',
        'TN': '2025-05-01',
        'UG': '2025-04-01',
        'ZA': '2023-07-01',
        'ZM': '2025-05-01',
        'MY': '2025-07-01'
    } %}

    case
        {% for country, ref_date in mapping.items() %}
            when {{ country_col }} = '{{ country }}'
                {% if date_col is not none %}
                    and {{ date_col }} >= '{{ ref_date }}'
                {% endif %}
                {% if vendor_col is not none %}
                    and {{ vendor_col }} = 'PAYSPACE'
                {% endif %}
            then true
        {% endfor %}
        else false
    end
{% endmacro %}
