{# predict の SQL が、fit したときの scikit-learn の predict_proba と同じ類型・確率を出すか。
   モデルの JSON の check に入れた町丁目で比べる。行が返ると失敗 #}

with expected as (
    select c.key_code, c.type, c.probability
    from read_json('reference/area_type/{{ var("area_type_model") }}.json', maximum_object_size = 104857600) m, unnest(m.check) as u(c)
)

select e.*, s.area_type, s.area_type_probability
from expected e
left join {{ ref('profile_small_area_type') }} s using (key_code)
where s.area_type is distinct from e.type
   or abs(s.area_type_probability - e.probability) > 1e-4
