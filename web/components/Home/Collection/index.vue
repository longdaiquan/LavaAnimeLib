<template>
  <div v-for="(collection, index) in collections" class="px-6 sm:px-0">
    <div v-if="index < showIndex">
      <!-- 大标题块 -->
      <div class="flex my-4">
        <div class="flex-wrap">
          <span class="whitespace-nowrap text-lg mr-2 font-medium">
            {{ collection.title }}
          </span>
          <span class="whitespace-nowrap text-sm sm:text-base opacity-50">
            {{ collection.subtitle }}
          </span>
        </div>
      </div>
      <!-- 内容总块 -->
      <div class="grid lg:grid-cols-1 gap-2">
        <!-- 单内容块 -->
        <div
          v-for="content in collection.content"
          class="bg-gray-50 dark:bg-zinc-800 rounded-md px-4 lg:px-6 py-3"
        >
          <!-- 小标题 -->
          <div class="opacity-60 md:text-base font-medium mb-2">
            {{ content.title }}
          </div>
          <HomeCollectionCards
            :ids="content.anime"
            class="flex flex-shrink-0"
          />
        </div>
      </div>
    </div>
    <UniListShowMore v-else v-if="index == showIndex" :onSee="showAdd" />
  </div>
</template>

<script setup>
const showIndex = ref(1);

const showAdd = () => {
  showIndex.value = showIndex.value + 1;
};

const collections = [
  {
    id: "2023-10",
    title: "📺 葬送的芙莉莲",
    subtitle: "2023年秋季 · 冒险奇幻",
    background: "",
    content: [
      {
        title: "葬送的芙莉莲 全28集",
        anime: [1],
      },
    ],
  },
];
</script>
