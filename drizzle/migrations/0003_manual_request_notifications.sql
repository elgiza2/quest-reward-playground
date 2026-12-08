CREATE TABLE public.lumi_request_notifications (
 request_id uuid NOT NULL REFERENCES public.lumi_manual_requests(id) ON DELETE CASCADE,
 phase text NOT NULL CHECK (phase IN ('created','paid','requested')),
 recipient_id bigint NOT NULL,
 claim_token uuid,
 claimed_at timestamptz,
 sent_at timestamptz,
 PRIMARY KEY(request_id,phase,recipient_id)
);
GRANT ALL ON public.lumi_request_notifications TO service_role;
ALTER TABLE public.lumi_request_notifications ENABLE ROW LEVEL SECURITY;
CREATE POLICY request_notifications_service_only ON public.lumi_request_notifications FOR ALL TO service_role USING (true) WITH CHECK (true);
CREATE FUNCTION public.lumi_claim_request_notification(p_request uuid,p_phase text,p_recipient bigint)
RETURNS uuid LANGUAGE plpgsql SET search_path=public AS $$
DECLARE token uuid := gen_random_uuid(); result uuid;
BEGIN
 IF NOT EXISTS (SELECT 1 FROM lumi_manual_requests WHERE id=p_request AND ((p_phase='created' AND kind='horse' AND status='pending') OR (p_phase='paid' AND kind IN ('horse','fee') AND status='paid') OR (p_phase='requested' AND kind='withdrawal' AND status='requested'))) THEN RETURN NULL; END IF;
 INSERT INTO lumi_request_notifications(request_id,phase,recipient_id,claim_token,claimed_at) VALUES(p_request,p_phase,p_recipient,token,now())
 ON CONFLICT(request_id,phase,recipient_id) DO UPDATE SET claim_token=EXCLUDED.claim_token,claimed_at=EXCLUDED.claimed_at
 WHERE lumi_request_notifications.sent_at IS NULL AND (lumi_request_notifications.claimed_at IS NULL OR lumi_request_notifications.claimed_at < now()-interval '2 minutes')
 RETURNING claim_token INTO result;
 RETURN result;
END $$;
REVOKE ALL ON FUNCTION public.lumi_claim_request_notification(uuid,text,bigint) FROM PUBLIC,anon,authenticated;
GRANT EXECUTE ON FUNCTION public.lumi_claim_request_notification(uuid,text,bigint) TO service_role;