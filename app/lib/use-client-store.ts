"use client";

import { useSyncExternalStore } from "react";
import { subscribeStorage } from "./storage";

export function useClientStore<T>(getClientSnapshot: () => T, getServerSnapshot: () => T): T {
  return useSyncExternalStore(subscribeStorage, getClientSnapshot, getServerSnapshot);
}
