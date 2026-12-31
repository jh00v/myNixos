{
  id = "dory";
  name = "Dory 2.0 4B";
  contextWindow = 131072;
  maxTokens = 8192;
  reasoning = true;
  samplingParams = {
    temperature = 1.0;
    top_p = 0.95;
  };
  compat = {
    supportsStore = false;
    supportsDeveloperRole = false;
    supportsReasoningEffort = false;
    thinkingFormat = "qwen-chat-template";
    maxTokensField = "max_tokens";
  };
}
