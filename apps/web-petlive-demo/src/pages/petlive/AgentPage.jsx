import { useCallback, useState } from 'react';
import { Check, Droplets, Sparkles, TrendingUp } from 'lucide-react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { Conversation, ConversationContent, ConversationScrollButton } from '../../components/ai-elements/conversation';
import { Message, MessageContent, MessageResponse } from '../../components/ai-elements/message';
import { PromptInput, PromptInputBody, PromptInputSubmit, PromptInputTextarea } from '../../components/ai-elements/prompt-input';
import { Suggestion, Suggestions } from '../../components/ai-elements/suggestion';
import CurrentPetSelector from '../../components/petlive/CurrentPetSelector';
import PetLivePage from '../../components/petlive/PetLivePage';
import { Button } from '../../components/ui/button';
import { resolveAgentActionOwner } from '../../features/petlive/agentThreads';
import { getAgentSuggestions } from '../../features/petlive/mockAgent';
import { MOCK_AGENT_STREAM_STATUS } from '../../features/petlive/mockAgentStream';
import { useMockAgentStream } from '../../hooks/useMockAgentStream';
import { usePetLive } from '../../hooks/usePetLive';

export default function AgentPage() {
  const navigate = useNavigate();
  const [params] = useSearchParams();
  const { locale, pets, selectedPet, addWater, t } = usePetLive();
  const initialPrompt = params.get('prompt') || '';
  const [input, setInput] = useState('');
  const suggestions = getAgentSuggestions(locale, selectedPet);
  const getGreeting = useCallback((pet) => t('agentGreeting', { name: pet.name }), [t]);
  const stream = useMockAgentStream({
    locale,
    pet: selectedPet,
    pets,
    getGreeting,
    initialPrompt,
  });
  const hasUserMessages = stream.hasUserMessages;

  const send = (text) => {
    if (stream.send(text)) setInput('');
  };

  const confirmWater = (message) => {
    if (!message.action || message.confirmed) return;
    const ownerPetId = resolveAgentActionOwner(message, pets.map((pet) => pet.id));
    if (!ownerPetId) return;
    addWater(ownerPetId, message.action.amount, 'agent');
    stream.updateMessage(message.id, { confirmed: true }, ownerPetId);
  };

  const handleAction = (message) => {
    const ownerPetId = resolveAgentActionOwner(message, pets.map((pet) => pet.id));
    if (!ownerPetId) return;
    if (message.action?.type === 'open-weight') {
      navigate('/health/weight', { state: { petId: ownerPetId } });
      return;
    }
    if (message.action?.type === 'start-diet-plan') {
      navigate('/recipes?source=agent', { state: { goal: message.action.goal, petId: ownerPetId } });
    }
  };

  return (
    <PetLivePage action={<CurrentPetSelector compact onSelect={stream.stop} showAddPet={false} />} back className="flex h-[100dvh] min-h-0 flex-col !bg-petlive-paper !pb-0 !text-petlive-ink" contentClassName="flex min-h-0 flex-1 flex-col !pt-0" subtitle={t('agentSubtitle')} title={t('agentTitle', { name: selectedPet.name })}>
      <div className="-mx-5 flex min-h-0 flex-1 flex-col">
        <Conversation className="min-h-0 flex-1">
          <ConversationContent className="gap-6 px-5 pb-5 pt-2">
            {stream.messages.map((message, index) => {
              const assistant = message.role === 'assistant';
              const startsAssistantGroup = assistant && stream.messages[index - 1]?.role !== 'assistant';
              return (
              <Message className={assistant ? 'max-w-full flex-row items-start gap-3' : undefined} from={message.role} key={message.id}>
                {assistant ? (
                  startsAssistantGroup
                    ? <span className="grid size-9 shrink-0 place-items-center overflow-hidden rounded-full bg-petlive-paper-2"><img alt={selectedPet.name} className="size-full object-contain" src={selectedPet.photo} /></span>
                    : <span aria-hidden className="size-9 shrink-0" />
                ) : null}
                <MessageContent
                  aria-live={message.role === 'assistant' ? 'polite' : undefined}
                  className={message.role === 'assistant'
                    ? 'w-full flex-1 border-l border-petlive-rule pl-4 text-petlive-ink'
                    : 'rounded-petlive-surface bg-petlive-ink px-4 py-3 text-petlive-paper-raised'}
                >
                  {message.status === MOCK_AGENT_STREAM_STATUS.pending ? (
                    <p className="flex min-h-6 items-center gap-2 text-sm text-petlive-muted"><span className="size-2 animate-pulse rounded-full bg-petlive-sand" />{t('agentPending', { name: selectedPet.name })}</p>
                  ) : (
                    <MessageResponse>
                      {message.text}
                      {message.status === MOCK_AGENT_STREAM_STATUS.streaming ? <span aria-hidden className="ml-1 inline-block h-4 w-px animate-pulse bg-petlive-moss align-middle" /> : null}
                    </MessageResponse>
                  )}
                  {message.status === MOCK_AGENT_STREAM_STATUS.stopped ? <p className="mt-2 text-xs text-petlive-muted">{t('agentStopped')}</p> : null}
                  {message.action?.type === 'confirm-water' ? (
                    <div className="mt-4 border-t border-petlive-rule pt-4 text-petlive-ink">
                      <div className="flex items-center gap-2"><Droplets className="size-5" /><strong>{message.action.amount} ml</strong></div>
                      <Button className="petlive-control mt-3 !h-11 w-full rounded-petlive-control bg-petlive-ink text-petlive-paper-raised" disabled={message.confirmed} onClick={() => confirmWater(message)} type="button">{message.confirmed ? <><Check />{t('confirmedWater', { amount: message.action.amount })}</> : t('confirmWater')}</Button>
                    </div>
                  ) : null}
                  {message.action?.type === 'open-weight' ? (
                    <Button className="petlive-control mt-4 !h-11 w-full rounded-petlive-control bg-petlive-ink text-petlive-paper-raised" onClick={() => handleAction(message)} type="button"><TrendingUp />{t('openWeightTrend')}</Button>
                  ) : null}
                  {message.action?.type === 'start-diet-plan' ? (
                    <Button className="petlive-control mt-4 !h-11 w-full rounded-petlive-control bg-petlive-ink text-petlive-paper-raised" onClick={() => handleAction(message)} type="button"><Sparkles />{t('startDietCustomization')}</Button>
                  ) : null}
                </MessageContent>
              </Message>
              );
            })}
          </ConversationContent>
          <ConversationScrollButton />
        </Conversation>
        <div className="border-t border-petlive-rule bg-petlive-paper px-5 pb-[max(16px,env(safe-area-inset-bottom))] pt-3">
          {!hasUserMessages ? (
            <section className="mb-1">
              <p className="mb-2 text-xs font-bold text-petlive-muted">{t('agentQuickStarts')}</p>
              <Suggestions>{suggestions.map((suggestion) => <Suggestion className="petlive-control max-w-[min(82vw,320px)] justify-start whitespace-normal rounded-petlive-control border-petlive-rule bg-petlive-paper-raised text-left leading-4 text-petlive-ink hover:bg-petlive-moss-soft" key={suggestion} onClick={send} suggestion={suggestion} />)}</Suggestions>
            </section>
          ) : null}
          <PromptInput className="rounded-petlive-surface border-petlive-rule bg-petlive-paper-raised shadow-petlive-sticky" onSubmit={({ text }) => send(text)}>
            <PromptInputBody>
              <PromptInputTextarea aria-label={t('agentPlaceholder', { name: selectedPet.name })} className="min-h-11 max-h-28 resize-y text-base text-petlive-ink placeholder:text-petlive-muted" onChange={(event) => setInput(event.target.value)} placeholder={t('agentPlaceholder', { name: selectedPet.name })} value={input} />
              <PromptInputSubmit
                className="petlive-control bg-petlive-ink text-petlive-paper-raised"
                disabled={!stream.isBusy && !input.trim()}
                label={stream.isBusy ? t('stop') : t('send')}
                onClick={stream.isBusy ? stream.stop : undefined}
                status={stream.status === MOCK_AGENT_STREAM_STATUS.pending ? 'submitted' : stream.status === MOCK_AGENT_STREAM_STATUS.streaming ? 'streaming' : 'ready'}
                type={stream.isBusy ? 'button' : 'submit'}
              />
            </PromptInputBody>
          </PromptInput>
        </div>
      </div>
    </PetLivePage>
  );
}
