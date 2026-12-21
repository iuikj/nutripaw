import { useEffect } from 'react';
import { motion as Motion, useMotionValue, useReducedMotion, useSpring, useTransform } from 'framer-motion';

export default function AnimatedNumber({ className = '', locale = 'en', value }) {
  const numericValue = Number.isFinite(Number(value)) ? Number(value) : 0;
  const reducedMotion = useReducedMotion();
  const motionValue = useMotionValue(numericValue);
  const springValue = useSpring(motionValue, { stiffness: 520, damping: 44, mass: 0.45 });
  const animatedValue = useTransform(springValue, (current) => (
    new Intl.NumberFormat(locale).format(Math.round(current))
  ));
  const formattedValue = new Intl.NumberFormat(locale).format(Math.round(numericValue));

  useEffect(() => {
    motionValue.set(numericValue);
  }, [motionValue, numericValue]);

  return (
    <span className={className}>
      <span className="sr-only">{formattedValue}</span>
      {reducedMotion
        ? <span aria-hidden="true">{formattedValue}</span>
        : <Motion.span aria-hidden="true">{animatedValue}</Motion.span>}
    </span>
  );
}
