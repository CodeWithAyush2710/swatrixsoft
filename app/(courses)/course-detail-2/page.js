"use client";

import React, { useEffect, use } from "react";
import { useRouter } from "next/navigation";

const CourseLayout = props => {
  const params = use(props.params);
  const router = useRouter();
  const postId = params.courseId;

  useEffect(() => {
    if (postId === undefined) {
      router.push("/course-card-2");
    }
  }, []);
};

export default CourseLayout;
