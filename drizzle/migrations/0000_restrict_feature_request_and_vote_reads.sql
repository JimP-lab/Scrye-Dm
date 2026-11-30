ALTER POLICY "read all feature requests" ON public.feature_requests
  TO authenticated
  USING ((select auth.uid()) = user_id);

ALTER POLICY "read all votes" ON public.feature_votes
  TO authenticated
  USING ((select auth.uid()) = user_id);