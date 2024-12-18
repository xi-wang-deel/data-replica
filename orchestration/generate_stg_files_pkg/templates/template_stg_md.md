# {{ model_name }}
{% for column in columns %}
{{ '{%' }} docs {{ model_name }}__{{ column.column_name }} {{ '%}' }}
{{ column.source_comment }}
{{ '{%' }} enddocs {{ '%}' }}
{% endfor %}
