import { useState } from 'react';
import { Bookmark, Heart, MessageCircle, Plus } from 'lucide-react';
import AnimatedNumber from '../../components/petlive/AnimatedNumber';
import PetLivePage from '../../components/petlive/PetLivePage';
import StrayAnimalMap from '../../components/petlive/StrayAnimalMap';
import TransitionPanel from '../../components/petlive/TransitionPanel';
import { petLiveProductAssets } from '../../features/petlive/productAssets';
import { usePetLive } from '../../hooks/usePetLive';
import { showToast } from '../../utils/toast';

const posts = [
  { id: 'p1', author: 'Momo & June', altKey: 'communityImageOneAlt', image: petLiveProductAssets.community.freshcook, imagePosition: 'object-[50%_52%]', textKey: 'communityPostOne', likes: 128 },
  { id: 'p2', author: 'Peter’s diary', altKey: 'communityImageTwoAlt', image: petLiveProductAssets.community.hydration, imagePosition: 'object-[50%_48%]', textKey: 'communityPostTwo', likes: 86 },
  { id: 'p3', author: 'Fresh food club', altKey: 'communityImageThreeAlt', image: petLiveProductAssets.community.freshBowl, imagePosition: 'object-[50%_44%]', textKey: 'communityPostThree', likes: 214 },
];

function CommunityMedia({ index, post, t }) {
  return (
    <img
      alt={t(post.altKey)}
      className={`h-52 w-full bg-petlive-paper-2 object-cover ${post.imagePosition}`}
      decoding="async"
      fetchPriority={index === 0 ? 'high' : 'auto'}
      height="208"
      loading={index === 0 ? 'eager' : 'lazy'}
      src={post.image}
      width="390"
    />
  );
}

export default function CommunityPage() {
  const { community, locale, toggleCommunity, t } = usePetLive();
  const [tab, setTab] = useState('feed');
  return (
    <PetLivePage action={<button aria-label={t('publish')} className="petlive-control grid size-11 cursor-pointer place-items-center rounded-full bg-petlive-ink text-petlive-paper-raised shadow-petlive-raised" onClick={() => showToast.info(t('publishUnavailable'))} type="button"><Plus className="size-5" /></button>} subtitle={t('communitySubtitle')} title={t('community')}>
      <div aria-label={t('communityViews')} className="mb-5 grid grid-cols-2 rounded-full border border-petlive-rule bg-petlive-paper-2 p-1" role="tablist">
        {[['feed', 'petCommunity'], ['map', 'strayMap']].map(([id, label]) => <button aria-controls="community-panel" aria-selected={tab === id} className={`petlive-control min-h-11 cursor-pointer rounded-full text-sm font-bold ${tab === id ? 'bg-petlive-ink text-petlive-paper-raised shadow-petlive-raised' : 'text-petlive-muted'}`} id={`community-tab-${id}`} key={id} onClick={() => setTab(id)} role="tab" type="button">{t(label)}</button>)}
      </div>
      <TransitionPanel activeKey={tab}>
        <div aria-labelledby={`community-tab-${tab}`} id="community-panel" role="tabpanel">
          {tab === 'feed' ? (
            <div className="space-y-4">
              {posts.map((post, index) => {
                const liked = community.liked.includes(post.id);
                const saved = community.saved.includes(post.id);
                const likeCount = post.likes + (liked ? 1 : 0);
                return (
                  <article className="overflow-hidden rounded-petlive-hero border border-petlive-rule bg-petlive-paper-raised shadow-petlive-raised" key={post.id}>
                    <CommunityMedia index={index} post={post} t={t} />
                    <div className="p-5">
                      <p className="text-xs font-bold text-petlive-muted">{post.author}</p>
                      <p className="mt-2 text-sm leading-6">{t(post.textKey)}</p>
                      <div className="mt-4 flex items-center gap-2">
                        <button aria-label={t(liked ? 'unlikePostCount' : 'likePostCount', { count: likeCount })} aria-pressed={liked} className={`petlive-control inline-flex min-h-11 cursor-pointer items-center gap-2 rounded-full px-3.5 text-xs font-bold ${liked ? 'bg-petlive-destructive-soft text-petlive-destructive' : 'bg-petlive-paper-2 text-petlive-ink-2'}`} onClick={() => toggleCommunity('liked', post.id)} type="button"><Heart className={`size-4 ${liked ? 'fill-current' : ''}`} /><AnimatedNumber locale={locale} value={likeCount} /></button>
                        <button className="petlive-control inline-flex min-h-11 cursor-pointer items-center gap-2 rounded-full bg-petlive-paper-2 px-3.5 text-xs font-bold text-petlive-ink-2" onClick={() => showToast.info(t('commentPreview'))} type="button"><MessageCircle className="size-4" />{t('comments')}</button>
                        <button aria-label={saved ? t('removeSavedPost') : t('savePost')} aria-pressed={saved} className={`petlive-control ml-auto grid size-11 cursor-pointer place-items-center rounded-full ${saved ? 'bg-petlive-moss-soft text-petlive-moss' : 'bg-petlive-paper-2 text-petlive-ink-2'}`} onClick={() => toggleCommunity('saved', post.id)} type="button"><Bookmark className={`size-4 ${saved ? 'fill-current' : ''}`} /></button>
                      </div>
                    </div>
                  </article>
                );
              })}
            </div>
          ) : (
            <StrayAnimalMap locale={locale} t={t} />
          )}
        </div>
      </TransitionPanel>
    </PetLivePage>
  );
}
