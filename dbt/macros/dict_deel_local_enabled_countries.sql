/*
    -- dict_deel_local_enabled_countries.sql

    This macro returns TRUE/FALSE values base on whether a given country, date and vendor satisfy
        a set of conditions defined in a static mapping.
    The macro takes three column references as arguments:
        - country_col: the name of the columns containing the alpha-2 country code
        - date_col: the name of column containing the date
        - vendor_col: the name of column containing the PAYSPACE vendor
    If the country matches a key in the dictionary, the date is equal to
        or greater than the associated reference date and the vendor is PAYSPACE, the macro
        returns `true`. Otherwise, it returns `false`.
    You can update the country-date mappings directly in the macro as needed
    Macro with hard-coded dictionary with countries with Deel Local (payspace) enabled and
        the date when the DL was enabled.
    Sheets with values to update on a quarterly basis:
        https://docs.google.com/spreadsheets/d/1ybHwOoa_0VMuxKTj_s4Xqf8NexIPlRiRmG7b030-x8Y/edit?gid=1847545775#gid=1847545775
    Slack channel: #temp-native-engines-payroll-dashboard
 */

{% macro dict_deel_local_enabled_countries(country_col, date_col, vendor_col) %}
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
        'ZA': '2023-07-01'
    } %}

    case
        {% for country, ref_date in mapping.items() %}
            when {{ country_col }} = '{{ country }}'
                 and {{ date_col }} >= '{{ ref_date }}'
                 and {{ vendor_col }} = 'PAYSPACE'
            then true
        {% endfor %}
        else false
    end
{% endmacro %}
