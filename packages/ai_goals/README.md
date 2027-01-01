# ai_goals

Goals that AI chooses the classes for. The listener names a topic, says how
much they know and in which languages to look, and gets a few complete classes
to look over. Those they keep become a goal on the Goals tab.

An app adds `aiGoalsOverrides` to its `ProviderScope`, `aiGoalMaker` to
`goalsOverrides` and `aiGoalRoutes` to `goalsTab`. It needs `playlists` too.
