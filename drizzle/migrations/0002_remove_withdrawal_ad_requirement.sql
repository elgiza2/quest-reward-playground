CREATE OR REPLACE FUNCTION public.lumi_request_withdrawal(p_player bigint, p_asset text, p_wallet text)
RETURNS uuid LANGUAGE plpgsql SET search_path TO public AS $function$
DECLARE s jsonb; available numeric; request_id uuid; balance_key text;
BEGIN
  IF p_asset NOT IN ('X','GRAM') OR length(p_wallet)<20 OR length(p_wallet)>120 THEN RAISE EXCEPTION 'Invalid withdrawal details'; END IF;
  balance_key := CASE p_asset WHEN 'X' THEN 'coins' ELSE 'gram' END;
  SELECT state INTO s FROM public.lumi_players WHERE id=p_player FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Unknown player'; END IF;
  IF coalesce((s->>'feePaid')::boolean,false) IS NOT TRUE THEN RAISE EXCEPTION 'Wallet verification required'; END IF;
  IF coalesce(jsonb_array_length(coalesce(s->'serverPurchases','[]'::jsonb)),0)<1 THEN RAISE EXCEPTION 'Horse ownership required'; END IF;
  IF EXISTS (SELECT 1 FROM public.lumi_manual_requests WHERE player_id=p_player AND kind='withdrawal' AND status='requested') THEN RAISE EXCEPTION 'A withdrawal is already pending'; END IF;
  available := coalesce((s->>balance_key)::numeric,0);
  IF available::text IN ('NaN','Infinity','-Infinity') OR (p_asset='X' AND available<150) OR (p_asset='GRAM' AND available<=0) THEN RAISE EXCEPTION 'Insufficient withdrawal balance'; END IF;
  INSERT INTO public.lumi_manual_requests(player_id,kind,status,asset,amount,wallet_address) VALUES(p_player,'withdrawal','requested',p_asset,available,p_wallet) RETURNING id INTO request_id;
  s := jsonb_set(s,ARRAY[balance_key],to_jsonb(0::numeric));
  UPDATE public.lumi_players SET state=s,version=version+1 WHERE id=p_player;
  RETURN request_id;
END $function$;
REVOKE EXECUTE ON FUNCTION public.lumi_request_withdrawal(bigint,text,text) FROM public,anon,authenticated;
GRANT EXECUTE ON FUNCTION public.lumi_request_withdrawal(bigint,text,text) TO service_role;