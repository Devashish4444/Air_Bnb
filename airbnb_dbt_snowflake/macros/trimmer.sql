{%- macro trimmer(column_name,node) -%}

    trim({{ column_name | upper }})

{%- endmacro -%}