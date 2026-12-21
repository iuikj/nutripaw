import { AnimatePresence, motion as Motion, useReducedMotion } from 'framer-motion';

const transition = { duration: 0.2, ease: [0.22, 1, 0.36, 1] };

export default function TransitionPanel({ activeKey, children, className = '' }) {
  const reducedMotion = useReducedMotion();

  if (reducedMotion) return <div className={className}>{children}</div>;

  return (
    <Motion.div className={className} layout transition={transition}>
      <AnimatePresence initial={false} mode="wait">
        <Motion.div
          animate={{ opacity: 1, y: 0 }}
          exit={{ opacity: 0, y: -6 }}
          initial={{ opacity: 0, y: 8 }}
          key={activeKey}
          transition={transition}
        >
          {children}
        </Motion.div>
      </AnimatePresence>
    </Motion.div>
  );
}
