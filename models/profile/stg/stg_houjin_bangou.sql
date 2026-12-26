{# houjin_bangou.legal_entities.legal_entity_numbers を読む。Queria の公開データセットの表をこのデータセットの raw とみなす。現存する法人だけを使う #}

select * from houjin_bangou.legal_entities.legal_entity_numbers
where not is_closed
