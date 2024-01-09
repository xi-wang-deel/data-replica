{% macro get_gpt_token_price(gpt_type) -%}

--GPT 4
CASE
    WHEN ({{ gpt_type }}) = 'gpt-4-1106-preview' THEN
        0.01
    WHEN ({{ gpt_type }}) = 'gpt-4-1106-vision-preview' THEN
        0.01
    WHEN ({{ gpt_type }}) = 'gpt-4' THEN
        0.03
    WHEN ({{ gpt_type }}) = 'gpt-4-0613' THEN
        0.03
    WHEN ({{ gpt_type }}) = 'gpt-4-32k' THEN
        0.06
    WHEN LEFT(({{ gpt_type }}),5) = 'gpt-4' THEN
        0.03

--GPT 3
    WHEN ({{ gpt_type }}) = 'gpt-3.5-turbo-1106' THEN
        0.0010
    WHEN ({{ gpt_type }}) = 'gpt-3.5-turbo-instruct' THEN
        0.0015
    WHEN LEFT(({{ gpt_type }}),7) = 'gpt-3.5' THEN
        0.0010

    END

{%- endmacro %}
