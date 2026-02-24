"use client";

import React, { useEffect, use } from "react";
import { useRouter } from "next/navigation";

const ShopLayout = props => {
  const params = use(props.params);
  const router = useRouter();
  const postId = params.singleId;

  useEffect(() => {
    if (postId === undefined) {
      router.push("/shop");
    }
  }, []);
};

export default ShopLayout;
