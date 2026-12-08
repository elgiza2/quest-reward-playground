import { useEffect, useRef, type ReactNode } from "react";
import { useLocation } from "@tanstack/react-router";
import { useReferrals } from "@/hooks/use-referrals";

export function AppScreen({ children, home = false }: { children: ReactNode; home?: boolean }) {
  useReferrals();
  const screen = useRef<HTMLDivElement>(null);
  const content = useRef<HTMLDivElement>(null);
  const location = useLocation();
  useEffect(() => { content.current?.closest("main")?.scrollTo(0, 0); }, [location.pathname]);
  useEffect(() => {
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    const pageAnim = content.current?.animate(
      [
        { opacity: 0, transform: "translateY(6px)" },
        { opacity: 1, transform: "translateY(0)" },
      ],
      { duration: 180, easing: "cubic-bezier(0.22, 1, 0.36, 1)", fill: "backwards" },
    );
    const animations = Array.from(screen.current?.querySelectorAll("[data-enter]") ?? []).map((element, index) =>
      element.animate(
        [
          { opacity: 0, transform: "translateY(12px)" },
          { opacity: 1, transform: "translateY(0)" },
        ],
        { duration: 180, delay: Math.min(index, 4) * 15, easing: "cubic-bezier(0.22, 1, 0.36, 1)", fill: "backwards" },
      ),
    );
    return () => {
      pageAnim?.cancel();
      animations.forEach((animation) => animation.cancel());
    };
  }, [location.pathname]);
  return (
    <div ref={screen} className={`stone-app ${home ? "is-home" : "is-content"}`}>
      <main className="stone-main">

        <div ref={content} className="relative z-10">{children}</div>
      </main>
    </div>
  );
}
