const amountPattern = /(\d+(?:\.\d+)?)\s*(?:ml|毫升)?/i;

export function getAgentSuggestions(locale, pet) {
  if (locale === 'zh-CN') {
    return [`帮我记录喝了 120 ml 水`, `看看 ${pet.name} 最近的体重`, '制定本月饮食计划', `讲讲 ${pet.breed} 常见的健康注意事项`, '你还记得我刚来家的时候吗？'];
  }
  return ['Record 120 ml of water', `Show ${pet.name}’s weight trend`, 'Create this month’s diet plan', `What should I know about ${pet.breed} health?`, 'Do you remember when I first came home?'];
}

export function resolveMockAgent(input, { locale, pet }) {
  const text = input.trim();
  const lower = text.toLowerCase();
  const amount = Number(text.match(amountPattern)?.[1] || 0);
  const zh = locale === 'zh-CN';

  if ((/水|喝|water|drink/.test(lower)) && amount > 0) {
    return {
      intent: 'water-record',
      text: zh ? `听到了！我今天喝了 ${amount} ml 水。确认后会和手动记录累加到同一份饮水数据里。` : `Got it — I drank ${amount} ml today. Confirm it and I’ll add it to the same water total used by manual records.`,
      action: { type: 'confirm-water', amount },
    };
  }
  if (/体重|weight|trend/.test(lower)) return {
    intent: 'weight',
    text: zh ? `我最近的体重是 ${pet.weight} kg，七天趋势整体平稳。打开详情就能看到完整曲线和记录。` : `My latest weight is ${pet.weight} kg and the seven-day trend is steady. Open the detail view for the full chart and records.`,
    action: { type: 'open-weight' },
  };
  if (/吃|食谱|餐单|饮食|diet|food|eat|recipe|meal plan/.test(lower)) return {
    intent: 'diet',
    text: zh ? `好呀，我会结合我的品种、${pet.weight} kg 体重、近期记录和 FreshCook 容量，完成一次可回看的引导式规划。` : `Let’s do it. I’ll use my breed, ${pet.weight} kg weight, recent records and FreshCook capacity in one complete guided planning run.`,
    action: { type: 'start-diet-plan', goal: text },
  };
  if (/品种|breed|ragdoll|golden|健康|health/.test(lower)) return { intent: 'breed-health', text: zh ? `${pet.breed} 的日常观察重点会出现在我的概览里。这里提供的是提醒和营养支持，不是医疗诊断。` : `My ${pet.breed} watch-outs appear in Overview. These are reminders and nutrition support, not medical diagnosis.` };
  if (/记得|第一次|memory|remember|陪伴|together/.test(lower)) return { intent: 'memory', text: zh ? `当然记得。你第一次叫我的名字时，我就把那一刻放进了我们的小档案里。现在，我更想陪你把每天的小事都记下来。` : `Of course. The first time you said my name became part of our little story. Now I want to help remember the everyday moments too.` };
  return { intent: 'fallback', text: zh ? '这句话我还不能可靠理解，但我可以帮你记录饮水、看看体重、聊饮食、品种健康和我们的回忆。试试下面的建议吧。' : 'I can’t reliably understand that yet, but I can record water, review weight, discuss diet, share breed health reminders, or revisit our memories. Try a suggestion below.' };
}
