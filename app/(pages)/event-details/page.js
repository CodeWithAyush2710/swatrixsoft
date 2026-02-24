"use client";

import React, { useEffect, use } from "react";
import { useRouter } from "next/navigation";

const EventLayout = props => {
  const params = use(props.params);
  const router = useRouter();
  const postId = params.eventId;

  useEffect(() => {
    if (postId === undefined) {
      router.push("/event-list");
    }
  }, []);
};

export default EventLayout;
