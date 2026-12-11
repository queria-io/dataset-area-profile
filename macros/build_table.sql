{# 公開しない、ビルドの間だけ使う途中の表 (メモリ上のデータベースなどに置く表) のマテリアライゼーション。
   作り方は table と同じ。tabledoc は table・view・incremental のモデルを公開する表として読み、
   作業場のカタログに無いと table-missing で止まるので、名前を分けて説明の対象から外す #}
{% materialization build_table, adapter='duckdb' %}
  {{ return(materialization_table_duckdb()) }}
{% endmaterialization %}
